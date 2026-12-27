import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

enum TtsPlaybackState { idle, loading, speaking, paused, error }

/// Manages on-device Text-to-Speech playback with Play, Pause, Stop, Replay,
/// and speed control via `flutter_tts`.
class TtsController extends ChangeNotifier {
  TtsController({FlutterTts? tts}) : _tts = tts ?? FlutterTts() {
    _configureHandlers();
  }

  final FlutterTts _tts;
  bool _configured = false;
  bool _disposed = false;

  TtsPlaybackState _state = TtsPlaybackState.idle;
  String? _activeId;
  String _lastText = '';
  double _speechRate = 0.48;
  String? _errorMessage;

  TtsPlaybackState get state => _state;
  String? get activeId => _activeId;
  String get lastText => _lastText;
  double get speechRate => _speechRate;
  String? get errorMessage => _errorMessage;
  bool get isSpeaking => _state == TtsPlaybackState.speaking;
  bool get isPaused => _state == TtsPlaybackState.paused;
  bool get isLoading => _state == TtsPlaybackState.loading;
  bool get canReplay => _lastText.trim().isNotEmpty;

  bool isActive(String id) =>
      _activeId == id &&
      (_state == TtsPlaybackState.speaking ||
          _state == TtsPlaybackState.paused ||
          _state == TtsPlaybackState.loading);

  void _configureHandlers() {
    _tts.setStartHandler(() {
      if (_disposed) return;
      _state = TtsPlaybackState.speaking;
      _errorMessage = null;
      notifyListeners();
    });
    _tts.setCompletionHandler(() {
      if (_disposed) return;
      _state = TtsPlaybackState.idle;
      _activeId = null;
      notifyListeners();
    });
    _tts.setCancelHandler(() {
      if (_disposed) return;
      _state = TtsPlaybackState.idle;
      _activeId = null;
      notifyListeners();
    });
    _tts.setPauseHandler(() {
      if (_disposed) return;
      _state = TtsPlaybackState.paused;
      notifyListeners();
    });
    _tts.setContinueHandler(() {
      if (_disposed) return;
      _state = TtsPlaybackState.speaking;
      notifyListeners();
    });
    _tts.setErrorHandler((dynamic message) {
      if (_disposed) return;
      _state = TtsPlaybackState.error;
      _errorMessage =
          'Audio playback unavailable on this device. Check device TTS voice settings.';
      _activeId = null;
      notifyListeners();
    });
  }

  Future<void> _ensureConfigured() async {
    if (_configured) return;
    try {
      await _tts.setLanguage('en-US');
    } catch (_) {
      try {
        await _tts.setLanguage('en-GB');
      } catch (_) {
        // Leave platform default English voice if language switch is unsupported.
      }
    }
    try {
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      await _tts.setSpeechRate(_speechRate);
      await _tts.awaitSpeakCompletion(false);
    } catch (_) {
      // Some platforms ignore optional audio configuration calls.
    }
    _configured = true;
  }

  Future<void> setSpeechRate(double rate) async {
    final clamped = rate.clamp(0.25, 0.75);
    if ((_speechRate - clamped).abs() < 0.005) return;
    _speechRate = clamped;
    notifyListeners();
    try {
      await _tts.setSpeechRate(_speechRate);
    } catch (_) {
      // Ignore unsupported dynamic rate updates.
    }
  }

  Future<void> speak(String text, {String? id, double? rate}) async {
    final cleaned = text.trim();
    if (cleaned.isEmpty || _disposed) return;

    if (rate != null) {
      _speechRate = rate.clamp(0.25, 0.75);
    }

    _activeId = id ?? cleaned;
    _lastText = cleaned;
    _state = TtsPlaybackState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _tts.stop();
      await _ensureConfigured();
      await _tts.setSpeechRate(_speechRate);
      final result = await _tts.speak(cleaned);
      if (result is int && result == 0) {
        if (_disposed) return;
        _state = TtsPlaybackState.error;
        _errorMessage =
            'Could not start audio playback. Verify a voice engine is installed.';
        notifyListeners();
      } else if (!_disposed && _state == TtsPlaybackState.loading) {
        // Some web/desktop engines do not fire startHandler immediately.
        _state = TtsPlaybackState.speaking;
        notifyListeners();
      }
    } catch (_) {
      if (_disposed) return;
      _state = TtsPlaybackState.error;
      _activeId = null;
      _errorMessage =
          'Text-to-Speech is unavailable in this environment. You can still read and practice all phrases.';
      notifyListeners();
    }
  }

  Future<void> pause() async {
    if (_disposed || _state != TtsPlaybackState.speaking) return;
    try {
      final result = await _tts.pause();
      if (result == 1 || kIsWeb) {
        _state = TtsPlaybackState.paused;
        notifyListeners();
      } else {
        // Fallback when platform engine does not support pause.
        await stop();
      }
    } catch (_) {
      await stop();
    }
  }

  Future<void> stop() async {
    if (_disposed) return;
    try {
      await _tts.stop();
    } catch (_) {
      // Ignore stop failures on uninitialized engines.
    }
    _state = TtsPlaybackState.idle;
    _activeId = null;
    notifyListeners();
  }

  Future<void> replay() async {
    if (_lastText.trim().isEmpty) return;
    await speak(_lastText, id: _activeId);
  }

  @override
  void dispose() {
    _disposed = true;
    try {
      final dynamic stopResult = _tts.stop();
      if (stopResult is Future) {
        stopResult.then((_) {}, onError: (_) {});
      }
    } catch (_) {
      // Safe cleanup during widget teardown.
    }
    super.dispose();
  }
}

/// Manages on-device microphone Speech-to-Text recognition lazily (requests
/// microphone permission ONLY when the user explicitly starts speaking).
class SpeechController extends ChangeNotifier {
  SpeechController({SpeechToText? speech})
      : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;
  bool _disposed = false;

  bool _isInitialized = false;
  bool _isAvailable = false;
  bool _isListening = false;
  bool _permissionDenied = false;
  String _recognizedText = '';
  String? _errorMessage;
  double _soundLevel = 0.0;
  String? _localeId;
  void Function(String finalText)? _onFinalCallback;

  bool get isInitialized => _isInitialized;
  bool get isAvailable => _isAvailable;
  bool get isListening => _isListening;
  bool get permissionDenied => _permissionDenied;
  String get recognizedText => _recognizedText;
  String? get errorMessage => _errorMessage;
  double get soundLevel => _soundLevel;

  Future<bool> initialize() async {
    if (_isInitialized) return _isAvailable;
    _errorMessage = null;
    _permissionDenied = false;

    try {
      final available = await _speech.initialize(
        onStatus: _handleStatus,
        onError: _handleError,
      );
      _isInitialized = true;
      _isAvailable = available;

      if (available) {
        try {
          final locales = await _speech.locales();
          final enUs = locales.where((l) => l.localeId.toLowerCase().startsWith('en_us'));
          final anyEn = locales.where((l) => l.localeId.toLowerCase().startsWith('en'));
          if (enUs.isNotEmpty) {
            _localeId = enUs.first.localeId;
          } else if (anyEn.isNotEmpty) {
            _localeId = anyEn.first.localeId;
          }
        } catch (_) {
          // Use platform default locale.
        }
      } else {
        _errorMessage =
            'Speech recognition is unavailable or microphone permission was denied. You can type your reply anytime.';
      }
      if (!_disposed) notifyListeners();
      return available;
    } catch (_) {
      _isInitialized = true;
      _isAvailable = false;
      _errorMessage =
          'Could not access the microphone. Check browser or device microphone permissions, or type your message instead.';
      if (!_disposed) notifyListeners();
      return false;
    }
  }

  Future<bool> startListening({
    void Function(String finalText)? onFinalResult,
    bool clearPrevious = true,
  }) async {
    if (_disposed || _isListening) return false;
    _onFinalCallback = onFinalResult;
    if (clearPrevious) {
      _recognizedText = '';
    }
    _errorMessage = null;
    _permissionDenied = false;
    notifyListeners();

    final available = await initialize();
    if (!available) return false;

    try {
      _isListening = true;
      notifyListeners();
      await _speech.listen(
        onResult: _handleResult,
        onSoundLevelChange: (level) {
          if (_disposed) return;
          _soundLevel = level;
          notifyListeners();
        },
        listenOptions: SpeechListenOptions(
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 4),
          localeId: _localeId,
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
        ),
      );
      return true;
    } catch (_) {
      _isListening = false;
      _errorMessage =
          'Could not start listening right now. Please retry or type your message.';
      if (!_disposed) notifyListeners();
      return false;
    }
  }

  Future<void> stopListening() async {
    if (!_isListening && !_speech.isListening) return;
    _isListening = false;
    _soundLevel = 0.0;
    try {
      await _speech.stop();
    } catch (_) {
      // Ignore stop failures.
    }
    if (!_disposed) notifyListeners();
  }

  Future<void> cancelListening() async {
    _isListening = false;
    _soundLevel = 0.0;
    _onFinalCallback = null;
    try {
      await _speech.cancel();
    } catch (_) {
      // Ignore cancel failures.
    }
    if (!_disposed) notifyListeners();
  }

  void clearTranscript() {
    _recognizedText = '';
    _errorMessage = null;
    notifyListeners();
  }

  void _handleResult(SpeechRecognitionResult result) {
    if (_disposed) return;
    _recognizedText = result.recognizedWords.trim();
    if (result.finalResult) {
      _isListening = false;
      _soundLevel = 0.0;
      final cb = _onFinalCallback;
      _onFinalCallback = null;
      notifyListeners();
      if (_recognizedText.isNotEmpty && cb != null) {
        cb(_recognizedText);
      }
      return;
    }
    notifyListeners();
  }

  void _handleStatus(String status) {
    if (_disposed) return;
    if (status == 'listening') {
      _isListening = true;
    } else if (status == 'done' || status == 'notListening') {
      _isListening = false;
      _soundLevel = 0.0;
    }
    notifyListeners();
  }

  void _handleError(SpeechRecognitionError error) {
    if (_disposed) return;
    _isListening = false;
    _soundLevel = 0.0;
    _onFinalCallback = null;
    final msg = error.errorMsg.toLowerCase();
    if (msg.contains('permission')) {
      _permissionDenied = true;
      _errorMessage =
          'Microphone permission is denied. Enable it in device or browser settings to practice speaking.';
    } else if (msg.contains('no_match')) {
      _errorMessage =
          'No clear speech detected. Move closer to the microphone and try again.';
    } else if (msg.contains('network')) {
      _errorMessage =
          'The speech engine reported a network issue. Retry when connected or type your response.';
    } else if (msg.contains('busy')) {
      _errorMessage = 'Microphone is currently busy. Wait a moment and retry.';
    } else {
      _errorMessage =
          'Speech recognition stopped (${error.errorMsg}). You can retry or type your text.';
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _onFinalCallback = null;
    try {
      _speech.cancel().then((_) {}, onError: (_) {});
    } catch (_) {
      // Safe cleanup.
    }
    super.dispose();
  }
}

/// Word-by-word comparison result between a target English phrase and the
/// recognized speech transcript.
@immutable
class PhraseMatchResult {
  const PhraseMatchResult({
    required this.targetTokens,
    required this.matchedIndices,
    required this.missingWords,
    required this.extraWords,
    required this.matchPercent,
    required this.feedbackTitle,
    required this.feedbackDetail,
  });

  final List<String> targetTokens;
  final Set<int> matchedIndices;
  final List<String> missingWords;
  final List<String> extraWords;
  final int matchPercent;
  final String feedbackTitle;
  final String feedbackDetail;

  bool get isStrongMatch => matchPercent >= 75;
}

/// Pure-Dart matcher comparing speech-to-text transcripts against a target
/// phrase. Clearly reports word-level matching (not acoustic pronunciation scoring).
abstract final class PhraseMatcher {
  static List<String> tokenize(String text) {
    final cleaned = text
        .toLowerCase()
        .replaceAll(RegExp(r"[^\w\s']"), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.isEmpty) return const <String>[];
    return cleaned.split(' ');
  }

  static PhraseMatchResult compare({
    required String targetPhrase,
    required String spokenText,
  }) {
    final displayTokens = targetPhrase
        .trim()
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty)
        .toList();
    final targetNormalized = displayTokens
        .map((token) => token.toLowerCase().replaceAll(RegExp(r"[^\w']"), ''))
        .toList();
    final spokenNormalized = tokenize(spokenText);

    if (displayTokens.isEmpty || spokenNormalized.isEmpty) {
      return PhraseMatchResult(
        targetTokens: displayTokens,
        matchedIndices: const <int>{},
        missingWords: displayTokens,
        extraWords: const <String>[],
        matchPercent: 0,
        feedbackTitle: 'No speech captured yet',
        feedbackDetail:
            'Tap the microphone and read the target phrase aloud to see word-match feedback.',
      );
    }

    final remainingSpoken = List<String>.from(spokenNormalized);
    final matchedIndices = <int>{};
    final missingWords = <String>[];

    for (var i = 0; i < targetNormalized.length; i++) {
      final word = targetNormalized[i];
      if (word.isEmpty) {
        matchedIndices.add(i);
        continue;
      }
      final idx = remainingSpoken.indexOf(word);
      if (idx != -1) {
        matchedIndices.add(i);
        remainingSpoken.removeAt(idx);
      } else {
        missingWords.add(displayTokens[i]);
      }
    }

    final percent = targetNormalized.isEmpty
        ? 0
        : ((matchedIndices.length / targetNormalized.length) * 100).round();

    final String title;
    final String detail;
    if (percent >= 90) {
      title = 'Excellent word match';
      detail =
          'Almost every word matched the target phrase. Note: speech recognition checks recognized words, not subtle accent or intonation.';
    } else if (percent >= 70) {
      title = 'Good attempt — keep refining';
      detail =
          'Most key words were recognized. Listen again at a slower speed and retry the highlighted words clearly.';
    } else if (percent >= 40) {
      title = 'Partial word match';
      detail =
          'Several target words were missed or heard differently. Try pausing slightly between phrases and speaking steadily.';
    } else {
      title = 'Try speaking once more';
      detail =
          'Few words matched the target phrase. Play the audio guide first, then tap Retry and speak clearly into the mic.';
    }

    return PhraseMatchResult(
      targetTokens: displayTokens,
      matchedIndices: matchedIndices,
      missingWords: missingWords,
      extraWords: remainingSpoken,
      matchPercent: percent,
      feedbackTitle: title,
      feedbackDetail: detail,
    );
  }
}
