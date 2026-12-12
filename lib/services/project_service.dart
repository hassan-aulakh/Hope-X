import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class FileNode {
  final String name, path;
  final bool isDir;
  final List<FileNode> children;
  FileNode(this.name, this.path, this.isDir, [this.children = const []]);
}

class ProjectService {
  static Future<Directory> root() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'HOPEX', 'projects'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static Future<List<String>> list() async {
    final r = await root();
    final names = r.listSync()
        .whereType<Directory>()
        .map((d) => p.basename(d.path))
        .toList()..sort();
    return names;
  }

  static Future<Directory> create(String name, {String template = 'webapp'}) async {
    final r = await root();
    final dir = Directory(p.join(r.path, name));
    if (await dir.exists()) throw Exception('project already exists');
    await dir.create(recursive: true);

    switch (template) {
      case 'webapp':
        await File(p.join(dir.path, 'index.html')).writeAsString(_index(name));
        await Directory(p.join(dir.path, 'css')).create();
        await Directory(p.join(dir.path, 'js')).create();
        await File(p.join(dir.path, 'css', 'style.css')).writeAsString(
            'body{margin:0;min-height:100vh;display:grid;place-items:center;'
            'font-family:system-ui;background:#07070b;color:#f5f5f7}');
        await File(p.join(dir.path, 'js', 'app.js')).writeAsString(
            "console.log('hope x ready');");
        break;
      case 'html':
        await File(p.join(dir.path, 'index.html')).writeAsString(_index(name));
        break;
      default:
        await File(p.join(dir.path, 'README.md')).writeAsString('# $name\n\nbuilt with HOPE X.\n');
    }
    return dir;
  }

  static Future<void> delete(String name) async {
    final r = await root();
    final dir = Directory(p.join(r.path, name));
    if (await dir.exists()) await dir.delete(recursive: true);
  }

  static Future<List<FileNode>> tree(Directory dir, {String? base}) async {
    final b = base ?? dir.path;
    final nodes = <FileNode>[];
    for (final e in dir.listSync()) {
      final rel = p.relative(e.path, from: b);
      if (rel.startsWith('.git')) continue;
      final name = p.basename(e.path);
      if (e is Directory) {
        nodes.add(FileNode(name, e.path, true, await tree(e, base: b)));
      } else {
        nodes.add(FileNode(name, e.path, false));
      }
    }
    nodes.sort((a, b) {
      if (a.isDir != b.isDir) return a.isDir ? -1 : 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return nodes;
  }

  static String _index(String name) => '''<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>$name · HOPE X</title>
<style>
  *{box-sizing:border-box}
  body{margin:0;min-height:100vh;display:grid;place-items:center;
       font-family:system-ui;background:radial-gradient(circle at 50% 0%,#3a0010,#07070b 60%);color:#f5f5f7}
  h1{font-size:2.6rem;letter-spacing:-.04em;margin:0}
  h1 span{color:#ff1744}
  p{color:#8d8d9e;font-size:.85rem;letter-spacing:.14em;text-transform:uppercase;margin-top:.6rem}
</style>
</head>
<body>
  <div style="text-align:center">
    <h1><span>X</span> $name</h1>
    <p>built with hope x</p>
  </div>
</body>
</html>
''';
}
