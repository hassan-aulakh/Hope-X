import 'dart:io';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../services/project_service.dart';
import '../services/zip_service.dart';
import '../theme.dart';
import '../widgets/glass.dart';
import 'about_screen.dart';
import 'editor_screen.dart';
import 'settings_screen.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});
  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  List<String> _projects = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _reload(); }

  Future<void> _reload() async {
    final p = await ProjectService.list();
    if (!mounted) return;
    setState(() { _projects = p; _loading = false; });
  }

  Future<void> _create() async {
    final ctl = TextEditingController();
    String tpl = 'webapp';
    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: kCard,
          title: Text('new project', style: bold(20)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: ctl, decoration: const InputDecoration(hintText: 'my-app')),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: tpl,
              dropdownColor: kCard2,
              items: const [
                DropdownMenuItem(value: 'webapp', child: Text('web app (html/css/js)')),
                DropdownMenuItem(value: 'html', child: Text('single html')),
                DropdownMenuItem(value: 'empty', child: Text('flutter / empty')),
              ],
              onChanged: (v) => setS(() => tpl = v ?? 'webapp'),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('cancel')),
            FilledButton(
              onPressed: () async {
                final n = ctl.text.trim();
                if (n.isEmpty) return;
                try { await ProjectService.create(n, template: tpl); } catch (_) {}
                if (ctx.mounted) Navigator.pop(ctx);
                _reload();
              },
              child: const Text('create'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _import() async {
    final XFile? file = await openFile(acceptedTypeGroups: [XTypeGroup(label: "zip", extensions: ["zip"])]);
        type: FileType.custom, allowedExtensions: ['zip']);
    if (file == null) return;
    final f = File(file.path);
    final name = f.uri.pathSegments.last.replaceAll('.zip', '');
    final root = await ProjectService.root();
    await ZipService.unzipTo(f, Directory('${root.path}/$name'));
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GlassBg(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const BrandMark(size: 46),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('HOPE X', style: bold(22, spacing: 1)),
                  Text('build · zip · push · ship', style: mono(9, color: kMuted)),
                ]),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const AboutScreen())),
                  icon: const Icon(Icons.info_outline_rounded, color: Colors.white54),
                ),
                IconButton(
                  onPressed: () async {
                    await Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const SettingsScreen()));
                    setState(() {});
                  },
                  icon: const Icon(Icons.tune_rounded, color: Colors.white70),
                ),
              ]),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(child: _action('new project', Icons.add_rounded, kRed, _create)),
                const SizedBox(width: 10),
                Expanded(child: _action('import zip', Icons.unarchive_rounded, kGreen, _import)),
              ]),
              const SizedBox(height: 22),
              Row(children: [
                Text('PROJECTS', style: bold(11, color: Colors.white38, weight: 700, spacing: 2)),
                const Spacer(),
                Text('${_projects.length}', style: mono(11, color: Colors.white38)),
              ]),
              const SizedBox(height: 10),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator(color: kRed))
                    : _projects.isEmpty
                        ? _empty()
                        : ListView.separated(
                            padding: const EdgeInsets.only(bottom: 20),
                            itemCount: _projects.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (_, i) => _tile(_projects[i]),
                          ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _action(String label, IconData icon, Color color, VoidCallback onTap) {
    return Glass(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Column(children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 8),
          Text(label, style: bold(12)),
        ]),
      ),
    );
  }

  Widget _empty() {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.auto_awesome_rounded, size: 42, color: kRed.withOpacity(0.5)),
        const SizedBox(height: 12),
        Text('koi project nahi', style: bold(14, color: Colors.white54)),
        const SizedBox(height: 4),
        Text('new project se shuru kar', style: mono(10, color: Colors.white30)),
      ]),
    );
  }

  Widget _tile(String name) {
    return Glass(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: InkWell(
        onTap: () async {
          await Navigator.push(context,
              MaterialPageRoute(builder: (_) => EditorScreen(project: name)));
          _reload();
        },
        borderRadius: BorderRadius.circular(24),
        child: Row(children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              color: kRed.withOpacity(0.12),
            ),
            child: const Icon(Icons.folder_rounded, color: kRed, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(name, style: bold(15))),
          IconButton(
            icon: const Icon(Icons.ios_share_rounded, size: 18, color: Colors.white54),
            onPressed: () async {
              final root = await ProjectService.root();
              final z = await ZipService.zipDir(Directory('${root.path}/$name'));
              await Share.shareXFiles([XFile(z.path)], text: 'from HOPE X');
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.white38),
            onPressed: () async {
              await ProjectService.delete(name);
              _reload();
            },
          ),
        ]),
      ),
    );
  }
}
