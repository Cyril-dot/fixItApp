import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/ai_service.dart';
import '../config.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/kente.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});
  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final _c = TextEditingController();
  final _scroll = ScrollController();
  final List<Map<String, String>> _history = [];
  bool _loading = false;

  static const _suggestions = [
    'Help me write a job post for a leaking roof',
    'What is a fair price for tiling a bathroom in Accra?',
    'How does escrow protect me?',
    'What should I do if a worker doesn\'t show up?',
  ];

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _c.text).trim();
    if (text.isEmpty || _loading) return;
    final key = context.read<AppState>().nvidiaApiKey;
    setState(() {
      _history.add({'role': 'user', 'content': text});
      _loading = true;
    });
    _c.clear();
    _jump();
    final reply = await AiService(key).chat(_history);
    if (!mounted) return;
    setState(() {
      _history.add({'role': 'assistant', 'content': reply});
      _loading = false;
    });
    _jump();
  }

  void _jump() => Future.delayed(const Duration(milliseconds: 120), () {
        if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
      });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final savedKey = context.watch<AppState>().nvidiaApiKey;
    final hasKey = savedKey.isNotEmpty ||
        (kDefaultNvidiaApiKey.isNotEmpty &&
            !kDefaultNvidiaApiKey.contains('PASTE_YOUR_KEY_HERE'));

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                      color: FxColors.gold, borderRadius: BorderRadius.circular(14)),
                  child: const Icon(Icons.auto_awesome_rounded, color: FxColors.ink),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('FixIt Assistant', style: theme.textTheme.displaySmall),
                      Text(hasKey ? 'Powered by NVIDIA · MiniMax M3' : 'Add your NVIDIA API key in Settings',
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: hasKey ? FxColors.forest : FxColors.flagRed)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _history.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const Center(child: AdinkraMark(size: 120)),
                      const SizedBox(height: 16),
                      Center(
                        child: Text('Ask anything about hiring, pricing,\nescrow or staying safe.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(height: 1.5)),
                      ),
                      const SizedBox(height: 24),
                      ..._suggestions.map((s) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: OutlinedButton(
                              onPressed: () => _send(s),
                              style: OutlinedButton.styleFrom(
                                  alignment: Alignment.centerLeft,
                                  padding: const EdgeInsets.all(16)),
                              child: Text(s, style: theme.textTheme.bodyMedium),
                            ),
                          )),
                    ],
                  )
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(20),
                    itemCount: _history.length + (_loading ? 1 : 0),
                    itemBuilder: (_, i) {
                      if (i == _history.length) {
                        return const Padding(
                          padding: EdgeInsets.all(12),
                          child: Row(
                            children: [
                              SizedBox(
                                  width: 18, height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2)),
                              SizedBox(width: 12),
                              Text('Thinking…'),
                            ],
                          ),
                        );
                      }
                      final m = _history[i];
                      final mine = m['role'] == 'user';
                      return Align(
                        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          constraints: BoxConstraints(
                              maxWidth: MediaQuery.of(context).size.width * .8),
                          decoration: BoxDecoration(
                            color: mine ? FxColors.gold : theme.colorScheme.surface,
                            border:
                                mine ? null : Border.all(color: theme.colorScheme.outline),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: SelectableText(m['content'] ?? '',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                  color: mine ? FxColors.ink : null, height: 1.45)),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _c,
                    decoration: const InputDecoration(hintText: 'Ask the assistant…'),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  style: IconButton.styleFrom(
                      backgroundColor: FxColors.gold, foregroundColor: FxColors.ink),
                  onPressed: _send,
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
