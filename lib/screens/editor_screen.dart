import 'dart:io';
import 'package:code_text_field/code_text_field.dart';
import 'package:flutter/material.dart';
import 'package:highlight/highlight.dart' show highlight;
import 'package:highlight/languages/css.dart' as css;
import 'package:highlight/languages/javascript.dart' as js;
import 'package:highlight/languages/xml.dart' as xml;
import 'package:path/path.dart' as p;
import 'package:webview_flutter/webview_flutter.dart';
import '../services/project_service.dart';
import '../theme.dart';
import '../widgets/glass.dart';
import 'settings_screen.dart';

class EditorScreen extends StatefulWidget {
  final String project;
  const EditorScreen({super.key, required this.project});
  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late Directory _root;
  List<FileNode> _tree = [];
  File? _current;
  CodeController? _code;
  String _status = 'ready';
  bool _preview = false, _busy = false;
  WebViewController? _web;

  @override
  void initState() {
    super.initState();
    highlight.registerLanguage('xml', xml.xml);
    highlight.registerLanguage('javascript', js.javascript);
    highlight.registerLanguage('css', css.css);
    _init();
  }

  Future<void> _init() async {
    final r = await ProjectService.root();
    _root = Directory(p.join(r.path, widget.project));
    _tree = await ProjectService.tree(_root);
    final first = _first(_tree);
    if (first != null) await _open(File(first));
    if (mounted) setState(() {});
  }

  String? _first(List<FileNode> nodes) {
    for (final n in nodes) {
      if (!n.isDir) return n.path;
      final f = _first(n.children);
      if (f != null) return f;
    }
    return null;
  }

  Future<void> _open(File f) async {
    final text = await f.readAsString();
    final ext = p.extension(f.path).replaceAll('.', '');
    final lang = {
      'html': xml.xml,
      'css': css.css,
      'js': js.javascript,
    }[ext] ?? xml.xml;
    
    setState(() {
      _current = f;
      _code = CodeController(text: text, language: lang);
      _preview = false;
    });
  }

  Future<void> _save() async {
    if (_current == null || _code == null) return;
    await _current!.writeAsString(_code!.text);
    setState(() => _status = 'saved · ${p.basename(_current!.path)}');
  }

  Future<void> _newFile() async {
    final ctl = TextEditingController();
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: kCard,
        title: Text('new file', style: bold(18)),
        content: TextField(
          controller: ctl,
          decoration: const InputDecoration(hintText: 'name.html'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('cancel')),
          FilledButton(
            onPressed: () async {
              final n = ctl.text.trim();
              if (n.isEmpty) return;
              final f = File(p.join(_root.path, n));
              await f.create(recursive: true);
              if (context.mounted) Navigator.pop(context);
              _tree = await ProjectService.tree(_root);
              _open(f);
            },
            child: const Text('create'),
          ),
        ],
      ),
    );
  }

  void _showPreview() {
    if (_current == null || !_current!.path.endsWith('.html')) {
      setState(() => _status = 'preview sirf html ke liye');
      return;
    }
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadFile(_current!.path);
    setState(() => _preview = true);
  }

  Future<void> _push() async {
    final gh = await SettingsScreen.service();
    if (gh == null) {
      setState(() => _status = 'pehle settings se github token daal');
      return;
    }
    setState(() { _busy = true; _status = 'pushing to github...'; });
    try {
      await gh.createRepo(widget.project);
      await gh.pushProject(repo: widget.project, dir: _root);
      setState(() => _status = 'pushed · build shuru');
    } catch (e) {
      setState(() => _status = 'push fail · $e');
    } finally {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        backgroundColor: const Color(0xFF0C0C12),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Row(children: [
                Expanded(child: Text(widget.project, style: bold(17))),
                IconButton(onPressed: _newFile, icon: const Icon(Icons.note_add_rounded)),
              ]),
              const Divider(color: Colors.white12),
              ..._tree.map(_tile),
            ],
          ),
        ),
      ),
      body: GlassBg(
        child: SafeArea(
          child: Column(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Row(children: [
                Builder(builder: (c) => IconButton(
                  onPressed: () => Scaffold.of(c).openDrawer(),
                  icon: const Icon(Icons.account_tree_rounded),
                )),
                Expanded(child: Text(
                  _current == null ? widget.project : p.basename(_current!.path),
                  style: bold(14),
                  overflow: TextOverflow.ellipsis,
                )),
                IconButton(onPressed: _save, icon: const Icon(Icons.save_rounded)),
                IconButton(
                  onPressed: _showPreview,
                  icon: Icon(Icons.visibility_rounded,
                      color: _preview ? kGreen : null),
                ),
                IconButton(
                  onPressed: _busy ? null : _push,
                  icon: _busy
                      ? const SizedBox(width: 16, height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: kRed))
                      : const Icon(Icons.cloud_upload_rounded, color: kRed),
                ),
              ]),
            ),
            Expanded(
              child: _preview && _web != null
                  ? WebViewWidget(controller: _web!)
                  : _code == null
                      ? const Center(child: Text('koi file khol'))
                      : Padding(
                          padding: const EdgeInsets.all(6),
                          child: CodeTheme(
                            data: CodeThemeData(styles: _monoTheme()),
                            child: SingleChildScrollView(
                              child: CodeField(
                                controller: _code!,
                                textStyle: const TextStyle(
                                    fontFamily: 'monospace', fontSize: 13, height: 1.5),
                                lineNumbers: true,
                              ),
                            ),
                          ),
                        ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.black26,
              child: Text(_status, style: mono(10, color: Colors.white60)),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _tile(FileNode n) {
    if (!n.isDir) {
      return ListTile(
        dense: true,
        leading: Icon(_iconFor(n.name), size: 18, color: Colors.white54),
        title: Text(n.name, style: const TextStyle(fontSize: 13)),
        onTap: () => _open(File(n.path)),
      );
    }
    return ExpansionTile(
      leading: const Icon(Icons.folder_rounded, size: 18, color: kRed),
      title: Text(n.name, style: const TextStyle(fontSize: 13)),
      children: n.children.map(_tile).toList(),
    );
  }

  IconData _iconFor(String n) {
    if (n.endsWith('.html')) return Icons.html_rounded;
    if (n.endsWith('.css')) return Icons.css_rounded;
    if (n.endsWith('.js')) return Icons.javascript_rounded;
    if (n.endsWith('.md')) return Icons.description_rounded;
    return Icons.insert_drive_file_rounded;
  }

  Map<String, TextStyle> _monoTheme() => {
    'root': const TextStyle(backgroundColor: Colors.transparent, color: Color(0xFFE6E6EC)),
    'keyword': const TextStyle(color: Color(0xFFFF5C8A), fontWeight: FontWeight.bold),
    'string': const TextStyle(color: Color(0xFF9BE38A)),
    'comment': const TextStyle(color: Color(0xFF6B6B7B), fontStyle: FontStyle.italic),
    'number': const TextStyle(color: Color(0xFF7CC7FF)),
    'built_in': const TextStyle(color: Color(0xFFFFC46B)),
    'tag': const TextStyle(color: Color(0xFFFF5C8A)),
    'attr': const TextStyle(color: Color(0xFFFFC46B)),
  };
}
