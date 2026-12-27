import 'package:material_ui/material_ui.dart';

import '../models/progress_models.dart';
import '../services/conversation_ai_service.dart';
import '../services/progress_repository.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';

/// Unified real Voice Conversation & AI Scenario Practice screen powered by
/// on-device Speech-to-Text (`speech_to_text`), Text-to-Speech (`flutter_tts`),
/// and CalloraLang's local conversational engine.
class VoiceConversationScreen extends StatefulWidget {
  const VoiceConversationScreen({
    super.key,
    required this.repository,
    required this.ttsController,
    this.scenario,
    this.initialSession,
    this.embeddedInTab = false,
  });

  final ProgressRepository repository;
  final TtsController ttsController;
  final AiScenario? scenario;
  final ConversationSession? initialSession;
  final bool embeddedInTab;

  @override
  State<VoiceConversationScreen> createState() =>
      _VoiceConversationScreenState();
}

class _VoiceConversationScreenState extends State<VoiceConversationScreen> {
  final SpeechController _speech = SpeechController();
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late String _sessionId;
  late String _scenarioId;
  late String _title;
  late List<ChatMessage> _messages;
  bool _autoSpeakReplies = true;
  bool _continuousMode = false;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _initSession(widget.initialSession);
    _speech.addListener(_onSpeechChanged);
  }

  void _initSession(ConversationSession? existing) {
    if (existing != null) {
      _sessionId = existing.id;
      _scenarioId = existing.scenarioId;
      _title = existing.title;
      _messages = List<ChatMessage>.from(existing.messages);
      return;
    }
    _sessionId = 'conv_${DateTime.now().microsecondsSinceEpoch}';
    if (widget.scenario != null) {
      final s = widget.scenario!;
      _scenarioId = s.id;
      _title = s.title;
      _messages = [
        ChatMessage(
          isUser: false,
          text: s.openingLine,
          coachingTip: s.openingTip,
          timestampIso: DateTime.now().toUtc().toIso8601String(),
        ),
      ];
    } else {
      _scenarioId = ConversationAiService.freeVoiceScenarioId;
      _title = 'Callora · Speaking Partner';
      _messages = [
        ChatMessage(
          isUser: false,
          text:
              'Hi there! I am Callora, your friendly English speaking partner. Tap the microphone whenever you are ready to chat, and I will reply out loud.',
          coachingTip:
              'Tip: Say hello, tell me about your day, or ask to practice an interview.',
          timestampIso: DateTime.now().toUtc().toIso8601String(),
        ),
      ];
    }
  }

  void _onSpeechChanged() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    _speech.removeListener(_onSpeechChanged);
    _speech.dispose();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  AiScenario? get _activeScenario =>
      widget.scenario ?? ConversationAiService.findScenario(_scenarioId);

  List<String> get _starters {
    final s = _activeScenario;
    if (s != null) return s.starterReplies;
    return const [
      'Hello! I want to practice speaking English today.',
      'My name is Ananya and I am a college student.',
      'Can we practice a quick job interview question?',
    ];
  }

  String? get _lastAiMessage {
    for (var i = _messages.length - 1; i >= 0; i--) {
      if (!_messages[i].isUser) return _messages[i].text;
    }
    return null;
  }

  Future<void> _startVoice() async {
    await widget.ttsController.stop();
    await _speech.startListening(
      onFinalResult: (finalText) {
        if (mounted && finalText.trim().isNotEmpty) {
          _sendUserMessage(finalText);
        }
      },
    );
  }

  Future<void> _stopAll() async {
    await _speech.stopListening();
    await widget.ttsController.stop();
  }

  Future<void> _replayLastReply() async {
    final last = _lastAiMessage;
    if (last == null || last.isEmpty) return;
    await _speech.stopListening();
    await widget.ttsController.speak(
      last,
      id: 'conv_replay_last',
      rate: widget.repository.state.speechRate,
    );
  }

  Future<void> _sendUserMessage(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || _isSending) return;
    _isSending = true;
    _textController.clear();
    _speech.clearTranscript();
    FocusScope.of(context).unfocus();

    final turnIndex = _messages.where((m) => m.isUser).length;
    final userMsg = ChatMessage(
      isUser: true,
      text: text,
      timestampIso: DateTime.now().toUtc().toIso8601String(),
    );

    final aiResult = ConversationAiService.respond(
      scenarioId: _scenarioId,
      userMessage: text,
      turnIndex: turnIndex,
    );
    final aiMsg = ChatMessage(
      isUser: false,
      text: aiResult.reply,
      coachingTip: aiResult.coachingTip,
      timestampIso: DateTime.now().toUtc().toIso8601String(),
    );

    setState(() {
      _messages = [..._messages, userMsg, aiMsg];
    });
    _scrollToBottom();

    // Persist session locally into Conversation History.
    final session = ConversationSession(
      id: _sessionId,
      scenarioId: _scenarioId,
      title: _title,
      messages: List<ChatMessage>.unmodifiable(_messages),
      updatedAtIso: DateTime.now().toUtc().toIso8601String(),
    );
    await widget.repository.saveConversationSession(session);
    _isSending = false;

    if (_autoSpeakReplies && mounted) {
      await widget.ttsController.speak(
        aiMsg.text,
        id: 'conv_msg_${_messages.length - 1}',
        rate: widget.repository.state.speechRate,
      );
    }

    if (_continuousMode && mounted && !_speech.isListening) {
      await _startVoice();
    }
  }

  void _resetConversation() {
    _stopAll();
    setState(() {
      _initSession(null);
    });
    ScaffoldMessenger.maybeOf(context)
      ?..clearSnackBars()
      ..showSnackBar(
        const SnackBar(content: Text('Started a fresh conversation.')),
      );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.jumpTo(
        _scrollController.position.maxScrollExtent + 120,
      );
    });
  }

  Widget _buildBody(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final hasUserMessages = _messages.any((m) => m.isUser);

    return ListenableBuilder(
      listenable: widget.ttsController,
      builder: (context, _) {
        final isSpeaking = widget.ttsController.isSpeaking ||
            widget.ttsController.isLoading;

        return Column(
          children: [
            // Compact scenario / status header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: GradientHeroBanner(
                gradient: semantic.heroGradient,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                borderRadius: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _speech.isListening
                                ? Icons.mic_rounded
                                : isSpeaking
                                    ? Icons.volume_up_rounded
                                    : Icons.forum_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _title,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                _speech.isListening
                                    ? 'Listening... speak clearly in English'
                                    : isSpeaking
                                        ? 'Playing audio reply...'
                                        : _activeScenario != null
                                            ? 'Roleplay with ${_activeScenario!.roleLabel} · On-device AI'
                                            : 'On-device STT, TTS & response engine',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.82),
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          key: const ValueKey('voice_continuous_toggle'),
                          tooltip: _continuousMode
                              ? 'Disable hands-free mode'
                              : 'Enable hands-free mode',
                          onPressed: () {
                            setState(
                              () => _continuousMode = !_continuousMode,
                            );
                          },
                          icon: Icon(
                            _continuousMode
                                ? Icons.headset_mic_rounded
                                : Icons.headset_off_outlined,
                            color: _continuousMode
                                ? const Color(0xFFF7E8D8)
                                : Colors.white.withValues(alpha: 0.72),
                            size: 20,
                          ),
                        ),
                        IconButton(
                          tooltip: _autoSpeakReplies
                              ? 'Mute auto audio reply'
                              : 'Enable auto audio reply',
                          onPressed: () {
                            setState(
                              () => _autoSpeakReplies = !_autoSpeakReplies,
                            );
                          },
                          icon: Icon(
                            _autoSpeakReplies
                                ? Icons.volume_up_rounded
                                : Icons.volume_off_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        IconButton(
                          tooltip: 'New conversation',
                          onPressed: _resetConversation,
                          icon: const Icon(
                            Icons.refresh_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Primary Start / Stop / Replay voice bar
                    Row(
                      children: [
                        Expanded(
                          child: _VoiceControlChip(
                            key: const ValueKey('voice_start_button'),
                            icon: Icons.mic_rounded,
                            label: _speech.isListening ? 'Listening' : 'Start',
                            active: _speech.isListening,
                            onTap: _speech.isListening ? null : _startVoice,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _VoiceControlChip(
                            key: const ValueKey('voice_stop_button'),
                            icon: Icons.stop_circle_outlined,
                            label: 'Stop',
                            active: false,
                            onTap: (_speech.isListening || isSpeaking)
                                ? _stopAll
                                : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _VoiceControlChip(
                            key: const ValueKey('voice_replay_button'),
                            icon: Icons.replay_rounded,
                            label: 'Replay',
                            active: false,
                            onTap: _lastAiMessage != null
                                ? _replayLastReply
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Error banner if mic/STT/TTS reports an issue
            if (_speech.errorMessage != null ||
                widget.ttsController.errorMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: semantic.coralContainer,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: semantic.coral.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: semantic.coral,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _speech.errorMessage ??
                              widget.ttsController.errorMessage!,
                          style: TextStyle(
                            fontSize: 11.8,
                            color: semantic.coral,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Live transcript preview while speaking
            if (_speech.isListening)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: PremiumSurfaceCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  borderColor: semantic.teal.withValues(alpha: 0.5),
                  backgroundColor: semantic.successContainer,
                  showShadow: false,
                  child: Row(
                    children: [
                      AcousticWaveGraphic(
                        color: semantic.teal,
                        width: 34,
                        height: 16,
                        opacity: 0.9,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _speech.recognizedText.isEmpty
                              ? 'Listening for your voice...'
                              : _speech.recognizedText,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: semantic.teal,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Chat message history
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                itemCount: _messages.length + (!hasUserMessages ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _messages.length) {
                    return _StarterChips(
                      starters: _starters,
                      onPick: _sendUserMessage,
                    );
                  }
                  final msg = _messages[index];
                  final msgId = 'conv_msg_$index';
                  final isMsgPlaying =
                      widget.ttsController.isActive(msgId) &&
                          widget.ttsController.isSpeaking;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ChatBubble(
                      message: msg,
                      senderLabel: msg.isUser
                          ? 'You'
                          : (_activeScenario?.roleLabel ?? 'CalloraLang Coach'),
                      isPlaying: isMsgPlaying,
                      onReplay: () async {
                        if (isMsgPlaying) {
                          await widget.ttsController.stop();
                        } else {
                          await widget.ttsController.speak(
                            msg.text,
                            id: msgId,
                            rate: widget.repository.state.speechRate,
                          );
                        }
                      },
                    ),
                  );
                },
              ),
            ),

            // Message composer + Microphone button
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(
                  top: BorderSide(color: semantic.cardBorder),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('voice_message_input'),
                      controller: _textController,
                      textInputAction: TextInputAction.send,
                      minLines: 1,
                      maxLines: 3,
                      onSubmitted: _sendUserMessage,
                      decoration: InputDecoration(
                        hintText: 'Speak or type your reply in English...',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        fillColor: semantic.subtleSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: Material(
                      color: _speech.isListening
                          ? semantic.coral
                          : theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        key: const ValueKey('voice_mic_button'),
                        borderRadius: BorderRadius.circular(14),
                        onTap: _speech.isListening ? _stopAll : _startVoice,
                        child: Icon(
                          _speech.isListening
                              ? Icons.stop_rounded
                              : Icons.mic_rounded,
                          color: theme.colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  SizedBox(
                    width: 44,
                    height: 48,
                    child: IconButton.filledTonal(
                      key: const ValueKey('voice_send_button'),
                      tooltip: 'Send message',
                      onPressed: () => _sendUserMessage(_textController.text),
                      icon: const Icon(Icons.send_rounded, size: 19),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    if (widget.embeddedInTab) {
      return _buildBody(context);
    }
    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: semantic.pageBackgroundGradient),
        child: SafeArea(child: _buildBody(context)),
      ),
    );
  }
}

class _VoiceControlChip extends StatelessWidget {
  const _VoiceControlChip({
    super.key,
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final bg = active
        ? const Color(0xFFF3DEC9)
        : Colors.white.withValues(alpha: enabled ? 0.16 : 0.08);
    final fg = active
        ? const Color(0xFF2D160B)
        : Colors.white.withValues(alpha: enabled ? 1.0 : 0.45);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: fg),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StarterChips extends StatelessWidget {
  const _StarterChips({
    required this.starters,
    required this.onPick,
  });

  final List<String> starters;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TRY SAYING',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: semantic.textMuted,
                ),
          ),
          const SizedBox(height: 8),
          for (final starter in starters) ...[
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onPick(starter),
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 7),
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: semantic.subtleSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: semantic.cardBorder),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 15,
                      color: semantic.milkChocolate,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        starter,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.message,
    required this.senderLabel,
    required this.isPlaying,
    required this.onReplay,
  });

  final ChatMessage message;
  final String senderLabel;
  final bool isPlaying;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final isUser = message.isUser;

    return Padding(
      padding: EdgeInsets.only(
        left: isUser ? 34 : 0,
        right: isUser ? 0 : 28,
      ),
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                senderLabel.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isUser ? semantic.teal : semantic.milkChocolate,
                  letterSpacing: 0.75,
                ),
              ),
              const SizedBox(width: 4),
              InkWell(
                onTap: onReplay,
                borderRadius: BorderRadius.circular(99),
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Icon(
                    isPlaying
                        ? Icons.stop_circle_rounded
                        : Icons.volume_up_outlined,
                    size: 16,
                    color: isPlaying ? semantic.coral : semantic.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isUser ? semantic.learnerBubble : semantic.callerBubble,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(isUser ? 16 : 4),
                topRight: Radius.circular(isUser ? 4 : 16),
                bottomLeft: const Radius.circular(16),
                bottomRight: const Radius.circular(16),
              ),
              border: Border.all(
                color: isUser
                    ? semantic.learnerBubbleBorder
                    : semantic.callerBubbleBorder,
              ),
            ),
            child: Text(
              message.text,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
            ),
          ),
          if (!isUser && message.coachingTip != null) ...[
            const SizedBox(height: 5),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.tips_and_updates_outlined,
                  size: 13.5,
                  color: semantic.caramel,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    message.coachingTip!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: semantic.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
