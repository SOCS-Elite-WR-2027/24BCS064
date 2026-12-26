import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../services/engines/inspection_assistant_engine.dart';
import '../../state/app_state.dart';

class _ChatMessage {
  const _ChatMessage({required this.fromUser, required this.text});
  final bool fromUser;
  final String text;
}

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final _engine = const InspectionAssistantEngine();
  final _controller = TextEditingController();
  final List<_ChatMessage> _messages = [
    const _ChatMessage(
      fromUser: false,
      text:
          'Hi! I am the BuyRight Auto offline inspection assistant. Ask about accident signs, engine checks, pricing, or whether your active vehicle looks worth buying.',
    ),
  ];

  static const List<String> _prompts = [
    'Is this vehicle worth buying?',
    'What are the signs of an accident?',
    'How can I identify engine problems?',
    'What should I inspect before buying?',
    'Is this vehicle overpriced?',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final reply = _engine.respond(
      trimmed,
      activeInspection: widget.appState.activeInspection,
    );
    setState(() {
      _messages.add(_ChatMessage(fromUser: true, text: trimmed));
      _messages.add(_ChatMessage(fromUser: false, text: reply));
    });
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Inspection Assistant')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                for (final prompt in _prompts) ...[
                  ActionChip(
                    label: Text(prompt),
                    onPressed: () => _send(prompt),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isDark = Theme.of(context).brightness == Brightness.dark;
                return Align(
                  alignment:
                      msg.fromUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 460),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: msg.fromUser
                          ? AppColors.orange
                          : (isDark ? AppColors.darkSurface : Colors.white),
                      borderRadius: BorderRadius.circular(14),
                      border: msg.fromUser
                          ? null
                          : Border.all(
                              color: AppColors.uninspected.withValues(alpha: 0.3),
                            ),
                    ),
                    child: Text(
                      msg.text,
                      style: TextStyle(
                        color: msg.fromUser ? Colors.white : null,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'Ask an inspection question...',
                      ),
                      onSubmitted: _send,
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => _send(_controller.text),
                    child: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
