import 'dart:convert';
import 'dart:io';
import 'package:archive/archive_io.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class GitHubService {
  final String token;
  GitHubService(this.token);

  static const _api = 'https://api.github.com'\;

  Map<String, String> get _h => {
    'Authorization': 'Bearer $token',
    'Accept': 'application/vnd.github+json',
    'X-GitHub-Api-Version': '2022-11-28',
    'Content-Type': 'application/json',
  };

  Future<String> login() async {
    final r = await http.get(Uri.parse('$_api/user'), headers: _h);
    if (r.statusCode != 200) throw Exception('auth ${r.statusCode}');
    return jsonDecode(r.body)['login'] as String;
  }

  Future<void> createRepo(String name) async {
    final r = await http.post(
      Uri.parse('$_api/user/repos'),
      headers: _h,
      body: jsonEncode({'name': name, 'private': false, 'auto_init': false}),
    );
    if (r.statusCode != 201 && r.statusCode != 422) {
      throw Exception('repo ${r.statusCode}: ${r.body}');
    }
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    final r = await http.post(Uri.parse('$_api$path'),
        headers: _h, body: jsonEncode(body));
    if (r.statusCode < 200 || r.statusCode >= 300) {
      throw Exception('$path ${r.statusCode}: ${r.body}');
    }
    return jsonDecode(r.body) as Map<String, dynamic>;
  }

  Future<void> pushProject({
    required String repo,
    required Directory dir,
    String branch = 'main',
    String message = 'push from HOPE X',
  }) async {
    final user = await login();
    await _writeWorkflow(dir);

    final tree = <Map<String, dynamic>>[];
    for (final f in dir.listSync(recursive: true).whereType<File>()) {
      final rel = p.relative(f.path, from: dir.path).replaceAll('\\\\', '/');
      if (rel.startsWith('.git/')) continue;
      final blob = await _post('/repos/$user/$repo/git/blobs', {
        'content': base64Encode(await f.readAsBytes()),
        'encoding': 'base64',
      });
      tree.add({'path': rel, 'mode': '100644', 'type': 'blob', 'sha': blob['sha']});
    }

    String? parent;
    final refRes = await http.get(
        Uri.parse('$_api/repos/$user/$repo/git/ref/heads/$branch'), headers: _h);
    if (refRes.statusCode == 200) {
      parent = jsonDecode(refRes.body)['object']['sha'] as String;
    }

    final newTree = await _post('/repos/$user/$repo/git/trees', {'tree': tree});
    final commit = await _post('/repos/$user/$repo/git/commits', {
      'message': message,
      'tree': newTree['sha'],
      if (parent != null) 'parents': [parent],
    });

    if (parent == null) {
      await _post('/repos/$user/$repo/git/refs',
          {'ref': 'refs/heads/$branch', 'sha': commit['sha']});
    } else {
      await http.patch(
        Uri.parse('$_api/repos/$user/$repo/git/refs/heads/$branch'),
        headers: _h,
        body: jsonEncode({'sha': commit['sha'], 'force': true}),
      );
    }
  }

  Future<void> _writeWorkflow(Directory dir) async {
    final wf = Directory(p.join(dir.path, '.github', 'workflows'));
    if (!await wf.exists()) await wf.create(recursive: true);
    await File(p.join(wf.path, 'build.yml')).writeAsString('''
name: build
on:
  push:
    branches: [ main ]
  workflow_dispatch:
jobs:
  apk:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with: { distribution: temurin, java-version: '17' }
      - uses: subosito/flutter-action@v2
        with: { channel: stable }
      - run: flutter create --project-name app --platforms android .
      - run: flutter pub get
      - run: flutter build apk --release
      - uses: actions/upload-artifact@v4
        with:
          name: apk
          path: build/app/outputs/flutter-apk/app-release.apk
''');
  }

  Future<Map<String, dynamic>?> latestRun(String repo) async {
    final user = await login();
    final r = await http.get(
        Uri.parse('$_api/repos/$user/$repo/actions/runs?per_page=1'), headers: _h);
    if (r.statusCode != 200) throw Exception('runs ${r.statusCode}');
    final runs = jsonDecode(r.body)['workflow_runs'] as List;
    if (runs.isEmpty) return null;
    return runs.first as Map<String, dynamic>;
  }

  Future<String> fetchLogs(String repo, int runId) async {
    final user = await login();
    final r = await http.get(
      Uri.parse('$_api/repos/$user/$repo/actions/runs/$runId/logs'),
      headers: _h,
    ).timeout(const Duration(seconds: 30));
    if (r.statusCode != 302 && r.statusCode != 200) {
      throw Exception('logs ${r.statusCode}');
    }
    final loc = r.headers['location'];
    if (loc == null) return utf8.decode(r.bodyBytes);
    final z = await http.get(Uri.parse(loc));
    final arc = ZipDecoder().decodeBytes(z.bodyBytes);
    final buf = StringBuffer();
    for (final f in arc) {
      if (!f.isFile) continue;
      buf.writeln('── ${f.name} ──');
      buf.writeln(utf8.decode(f.content as List<int>, allowMalformed: true));
    }
    return buf.toString();
  }

  Future<File?> downloadApk(String repo, int runId) async {
    final user = await login();
    final r = await http.get(
        Uri.parse('$_api/repos/$user/$repo/actions/runs/$runId/artifacts'), headers: _h);
    final arts = jsonDecode(r.body)['artifacts'] as List;
    if (arts.isEmpty) return null;

    final redir = await http.get(Uri.parse(arts.first['archive_download_url'] as String),
        headers: _h);
    final loc = redir.headers['location'];
    if (loc == null) throw Exception('artifact redirect missing');
    final bytes = await http.get(Uri.parse(loc));

    final arc = ZipDecoder().decodeBytes(bytes.bodyBytes);
    final tmp = await getTemporaryDirectory();
    for (final f in arc) {
      if (f.isFile && f.name.endsWith('.apk')) {
        final out = File(p.join(tmp.path, f.name));
        await out.writeAsBytes(f.content as List<int>);
        return out;
      }
    }
    return null;
  }

  static Future<String> aiFix({
    required String baseUrl,
    required String apiKey,
    required String model,
    required String error,
    required String code,
  }) async {
    final r = await http.post(
      Uri.parse('$baseUrl/chat/completions'),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': model,
        'messages': [
          {'role': 'system',
            'content': 'You are a senior Flutter engineer. Fix the build error. Reply with the full corrected file only, no explanation.'},
          {'role': 'user', 'content': 'ERROR:\n$error\n\nFILE:\n$code'},
        ],
      }),
    );
    if (r.statusCode != 200) throw Exception('ai ${r.body}');
    return jsonDecode(r.body)['choices'][0]['message']['content'] as String;
  }
}
