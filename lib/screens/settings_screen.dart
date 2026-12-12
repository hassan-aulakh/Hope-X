import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../services/github_service.dart';
import '../theme.dart';
import '../widgets/glass.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  static const _store = FlutterSecureStorage();

  static Future<GitHubService?> service() async {
    final t = await _store.read(key: 'gh_token');
    if (t == null || t.isEmpty) return null;
    return GitHubService(t);
  }

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _token  = TextEditingController();
  final _aiKey  = TextEditingController();
  final _aiBase = TextEditingController(text: 'https://openrouter.ai/api/v1');
  final _aiModel = TextEditingController(text: 'meta-llama/llama-3.1-8b-instruct:free');
  String _msg = '';

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    const s = FlutterSecureStorage();
    _token.text = await s.read(key: 'gh_token') ?? '';
    _aiKey.text = await s.read(key: 'ai_key') ?? '';
    _aiBase.text = await s.read(key: 'ai_base') ?? _aiBase.text;
    _aiModel.text = await s.read(key: 'ai_model') ?? _aiModel.text;
    if (mounted) setState(() {});
  }

  Future<void> _save() async {
    const s = FlutterSecureStorage();
    await s.write(key: 'gh_token', value: _token.text.trim());
    await s.write(key: 'ai_key', value: _aiKey.text.trim());
    await s.write(key: 'ai_base', value: _aiBase.text.trim());
    await s.write(key: 'ai_model', value: _aiModel.text.trim());
    setState(() => _msg = 'saved');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('settings', style: bold(18))),
      extendBodyBehindAppBar: true,
      body: GlassBg(
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.all(18), children: [
            Glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.key_rounded, size: 18, color: kRed),
                const SizedBox(width: 8),
                Text('GitHub', style: bold(16)),
              ]),
              const SizedBox(height: 6),
              Text('fine-grained token · scopes: repo + workflow',
                  style: mono(10, color: kMuted)),
              const SizedBox(height: 12),
              TextField(controller: _token, obscureText: true,
                  decoration: const InputDecoration(hintText: 'ghp_...')),
            ])),
            const SizedBox(height: 14),
            Glass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.auto_awesome_rounded, size: 18, color: kGreen),
                const SizedBox(width: 8),
                Text('AI code fix', style: bold(16)),
              ]),
              const SizedBox(height: 6),
              Text('openrouter free model bhi chalega · apni key',
                  style: mono(10, color: kMuted)),
              const SizedBox(height: 12),
              TextField(controller: _aiBase,
                  decoration: const InputDecoration(hintText: 'base url')),
              const SizedBox(height: 8),
              TextField(controller: _aiModel,
                  decoration: const InputDecoration(hintText: 'model id')),
              const SizedBox(height: 8),
              TextField(controller: _aiKey, obscureText: true,
                  decoration: const InputDecoration(hintText: 'sk-...')),
            ])),
            const SizedBox(height: 22),
            FilledButton(onPressed: _save, child: Text('SAVE', style: bold(13, spacing: 2))),
            const SizedBox(height: 12),
            Center(child: Text(_msg, style: mono(10, color: kGreen))),
            const SizedBox(height: 30),
            Center(child: Text('HOPE X · v1.0', style: mono(10, color: Colors.white24))),
            const SizedBox(height: 4),
            Center(child: Text('2026 · HASSAN HACKER', style: mono(10, color: Colors.white24))),
          ]),
        ),
      ),
    );
  }
}
