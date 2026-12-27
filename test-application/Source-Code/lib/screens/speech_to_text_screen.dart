import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/progress_repository.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';

/// Clean Speech-to-Text converter using on-device `speech_to_text` to convert
/// spoken English directly into editable text with copy and audio playback.
class SpeechToTextScreen extends StatefulWidget {
  const SpeechToTextScreen({
    super.key,
    required this.repository,
    required this.ttsController,
  });

  final ProgressRepository repository;
  final TtsController ttsController;

  @override
  State<SpeechToTextScreen> createState() => _SpeechToTextScreenState();
}

class _SpeechToTextScreenState extends State<SpeechToTextScreen> {
  final SpeechController _speech = SpeechController();
  final TextEditingController _textController = TextEditingController();
  String _savedText = '';

  @override
  void initState() {
    super.initState();
    _speech.addListener(_onSpeechChanged);
  }

  void _onSpeechChanged() {
    if (!mounted) return;
    if (_speech.recognizedText.isNotEmpty) {
      final combined = _savedText.isEmpty
          ? _speech.recognizedText
          : '$_savedText ${_speech.recognizedText}';
      _textController.text = combined;
      _textController.selection = TextSelection.collapsed(
        offset: _textController.text.length,
      );
    }
    setState(() {});
  }

  @override
  void dispose() {
    _speech.removeListener(_onSpeechChanged);
    _speech.dispose();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _toggleListening() async {
    if (_speech.isListening) {
      await _speech.stopListening();
      _savedText = _textController.text.trim();
      _speech.clearTranscript();
      return;
    }
    _savedText = _textController.text.trim();
    _speech.clearTranscript();
    await widget.ttsController.stop();
    await _speech.startListening(
      onFinalResult: (finalText) {
        if (!mounted || finalText.trim().isEmpty) return;
        setState(() {
          final updated = _savedText.isEmpty
              ? finalText.trim()
              : '$_savedText ${finalText.trim()}';
          _textController.text = updated;
          _savedText = updated;
          _speech.clearTranscript();
        });
      },
    );
  }

  void _copyText() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.maybeOf(context)
      ?..clearSnackBars()
      ..showSnackBar(
        const SnackBar(content: Text('Copied text to clipboard.')),
      );
  }

  void _clearText() {
    _speech.stopListening();
    _speech.clearTranscript();
    setState(() {
      _savedText = '';
      _textController.clear();
    });
  }

  void _playText() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _speech.stopListening();
    widget.ttsController.speak(
      text,
      id: 'stt_playback',
      rate: widget.repository.state.speechRate,
    );
  }

  int get _wordCount {
    final text = _textController.text.trim();
    if (text.isEmpty) return 0;
    return text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final hasText = _textController.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Speech to Text'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
        children: [
          Text(
            'Tap the microphone and speak in English. Your words appear below as editable text.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: semantic.textMuted,
            ),
          ),
          const SizedBox(height: 16),

          // Microphone Control Card
          PremiumSurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              children: [
                GestureDetector(
                  key: const ValueKey('stt_mic_button'),
                  onTap: _toggleListening,
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _speech.isListening
                          ? semantic.coral
                          : colorScheme.primary,
                    ),
                    child: Icon(
                      _speech.isListening
                          ? Icons.stop_rounded
                          : Icons.mic_rounded,
                      color: Colors.white,
                      size: 38,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  _speech.isListening
                      ? 'Listening... tap to stop'
                      : 'Tap microphone to start speaking',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: _speech.isListening
                        ? semantic.coral
                        : colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (_speech.errorMessage != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _speech.errorMessage!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: semantic.coral,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Converted Text Card
          PremiumSurfaceCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'RECOGNIZED TEXT',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                    MetaPill(
                      label: '$_wordCount ${_wordCount == 1 ? 'word' : 'words'}',
                      backgroundColor: semantic.subtleSurface,
                      foregroundColor: semantic.textMuted,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const ValueKey('stt_text_field'),
                  controller: _textController,
                  maxLines: 7,
                  onChanged: (value) {
                    _savedText = value.trim();
                    setState(() {});
                  },
                  decoration: const InputDecoration(
                    hintText: 'Your spoken English text will appear here...',
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      key: const ValueKey('stt_play_button'),
                      onPressed: hasText ? _playText : null,
                      icon: const Icon(Icons.volume_up_rounded, size: 18),
                      label: const Text('Listen Back'),
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey('stt_copy_button'),
                      onPressed: hasText ? _copyText : null,
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('Copy'),
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey('stt_clear_button'),
                      onPressed: hasText ? _clearText : null,
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: const Text('Clear'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
