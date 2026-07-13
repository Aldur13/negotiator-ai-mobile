import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../state/chat_session_controller.dart';
import '../theme.dart';
import '../widgets/memory_panel.dart';
import '../widgets/message_bubble.dart';
import '../widgets/style_gauge.dart';
import '../widgets/suggestion_cards.dart';
import '../widgets/typing_dots.dart';
import '../widgets/whatif_panel.dart';

class PracticeScreen extends ConsumerStatefulWidget {
  final int sessionId;

  const PracticeScreen({super.key, required this.sessionId});

  @override
  ConsumerState<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends ConsumerState<PracticeScreen> {
  final _textCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  String? _lastAlertShown;

  ChatParams get _params => (kind: 'practice', sessionId: widget.sessionId);

  @override
  void dispose() {
    _textCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (!_scrollCtrl.hasClients) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollCtrl.hasClients) return;
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  void _send() {
    final text = _textCtrl.text;
    if (text.trim().isEmpty) return;
    ref.read(chatSessionProvider(_params).notifier).sendUserMessage(text);
    _textCtrl.clear();
    _scrollToBottom();
  }

  void _showCoachSheet(BuildContext context) {
    final chat = ref.read(chatSessionProvider(_params));
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.92,
        expand: false,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(16),
          children: [
            if (chat.coach != null) ...[
              MemoryPanel(memory: chat.coach!.memory),
              const SizedBox(height: 16),
              StyleGauge(style: chat.coach!.opponentStyle),
              const SizedBox(height: 16),
            ] else
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No coaching data yet — send a message first.', style: TextStyle(color: Colors.white54)),
              ),
            WhatIfPanel(sessionId: widget.sessionId),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chat = ref.watch(chatSessionProvider(_params));

    ref.listen(chatSessionProvider(_params), (prev, next) {
      if (next.lastBatnaAlert != null && next.lastBatnaAlert != _lastAlertShown) {
        _lastAlertShown = next.lastBatnaAlert;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.bad,
            content: Text(next.lastBatnaAlert!),
          ),
        );
      }
      if (next.messages.length != prev?.messages.length || next.streamingText != prev?.streamingText) {
        _scrollToBottom();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Practice'),
            const SizedBox(width: 8),
            if (chat.personality != null) Chip(label: Text(chat.personality!), visualDensity: VisualDensity.compact),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Icon(
              chat.connected ? Icons.wifi : Icons.wifi_off,
              size: 18,
              color: chat.connected ? AppColors.good : Colors.white38,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.psychology_outlined),
            onPressed: () => _showCoachSheet(context),
          ),
          IconButton(
            icon: const Icon(Icons.flag_outlined),
            tooltip: 'End & score',
            onPressed: () => context.push('/report/${widget.sessionId}'),
          ),
        ],
      ),
      body: chat.loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.all(12),
                    children: [
                      for (final m in chat.messages) MessageBubble(message: m, isUser: m.role == 'user'),
                      if (chat.streamingText != null)
                        MessageBubble(streamingText: chat.streamingText, isUser: false),
                      if (chat.thinking && chat.streamingText == null) const TypingDots(),
                      if (chat.error != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(chat.error!, style: const TextStyle(color: AppColors.bad, fontSize: 12)),
                        ),
                    ],
                  ),
                ),
                if (chat.coach != null && chat.coach!.suggestions.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SuggestionCards(
                      suggestions: chat.coach!.suggestions,
                      onPick: (text) => _textCtrl.text = text,
                    ),
                  ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _textCtrl,
                            minLines: 1,
                            maxLines: 4,
                            decoration: const InputDecoration(hintText: 'Type your reply…'),
                            onSubmitted: (_) => _send(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          onPressed: chat.busyTurn ? null : _send,
                          icon: chat.busyTurn
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Icon(Icons.send),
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
