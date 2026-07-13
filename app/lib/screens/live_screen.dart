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

class LiveScreen extends ConsumerStatefulWidget {
  final int sessionId;

  const LiveScreen({super.key, required this.sessionId});

  @override
  ConsumerState<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends ConsumerState<LiveScreen> {
  final _textCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  String? _lastAlertShown;
  bool _speakerIsOpponent = true;

  ChatParams get _params => (kind: 'live', sessionId: widget.sessionId);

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
    final notifier = ref.read(chatSessionProvider(_params).notifier);
    if (_speakerIsOpponent) {
      notifier.sendOpponentMessage(text);
    } else {
      notifier.sendUserMessage(text);
    }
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
                child: Text('No coaching data yet — log what the other side said first.',
                    style: TextStyle(color: Colors.white54)),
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
          SnackBar(backgroundColor: AppColors.bad, content: Text(next.lastBatnaAlert!)),
        );
      }
      if (next.messages.length != prev?.messages.length) {
        _scrollToBottom();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live coaching'),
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
                      if (chat.thinking) const TypingDots(),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(value: true, label: Text('They said')),
                            ButtonSegment(value: false, label: Text('I said')),
                          ],
                          selected: {_speakerIsOpponent},
                          showSelectedIcon: false,
                          onSelectionChanged: (s) => setState(() => _speakerIsOpponent = s.first),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _textCtrl,
                                minLines: 1,
                                maxLines: 4,
                                decoration: InputDecoration(
                                  hintText: _speakerIsOpponent
                                      ? 'What did they just say?'
                                      : 'What did you just say?',
                                ),
                                onSubmitted: (_) => _send(),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filled(onPressed: _send, icon: const Icon(Icons.send)),
                          ],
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
