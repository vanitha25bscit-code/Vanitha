import 'package:flutter/foundation.dart';

import '../data/writing_data.dart';
import 'grammar_checker_service.dart';

@immutable
class WritingFeedback {
  const WritingFeedback({
    required this.exerciseId,
    required this.scorePercent,
    required this.grammarResult,
    required this.matchedKeyPhrases,
    required this.missingKeyPhrases,
    required this.wordCount,
    required this.sentenceCount,
    required this.suggestions,
    required this.summary,
  });

  final String exerciseId;
  final int scorePercent;
  final GrammarCheckResult grammarResult;
  final List<String> matchedKeyPhrases;
  final List<String> missingKeyPhrases;
  final int wordCount;
  final int sentenceCount;
  final List<String> suggestions;
  final String summary;

  bool get hasGrammarIssues => grammarResult.hasIssues;

  bool get isStrong => scorePercent >= 80;
}

/// Offline writing feedback combining grammar correction, key-detail coverage,
/// and suggested length for each guided writing task.
abstract final class WritingCoachService {
  static WritingFeedback evaluate({
    required WritingExercise exercise,
    required String text,
  }) {
    final trimmed = text.trim();
    final grammar = GrammarCheckerService.check(trimmed);
    if (trimmed.isEmpty) {
      return WritingFeedback(
        exerciseId: exercise.id,
        scorePercent: 0,
        grammarResult: grammar,
        matchedKeyPhrases: const [],
        missingKeyPhrases: exercise.keyPhrases,
        wordCount: 0,
        sentenceCount: 0,
        suggestions: const [
          'Write a few sentences first, then tap Check Writing for feedback.',
        ],
        summary: 'Start writing to see your score and tips.',
      );
    }

    final words = trimmed
        .split(RegExp(r'\s+'))
        .where((word) => word.trim().isNotEmpty)
        .toList();
    final wordCount = words.length;
    final sentenceCount = trimmed
        .split(RegExp(r'[.!?]+'))
        .where((sentence) => sentence.trim().isNotEmpty)
        .length;
    final lower = trimmed.toLowerCase();
    final matched = <String>[];
    final missing = <String>[];
    for (final phrase in exercise.keyPhrases) {
      if (lower.contains(phrase.toLowerCase())) {
        matched.add(phrase);
      } else {
        missing.add(phrase);
      }
    }

    final grammarRatio = (grammar.hasIssues
            ? 1 - (grammar.issues.length * 0.12)
            : 1.0)
        .clamp(0.35, 1.0)
        .toDouble();
    final keywordRatio = exercise.keyPhrases.isEmpty
        ? 1.0
        : matched.length / exercise.keyPhrases.length;
    final lengthRatio =
        (wordCount / exercise.minWords).clamp(0.0, 1.0).toDouble();
    final score = ((grammarRatio * 0.45) +
            (keywordRatio * 0.35) +
            (lengthRatio * 0.2)) *
        100;
    final scorePercent = score.round().clamp(0, 100).toInt();

    final suggestions = <String>[];
    if (wordCount < exercise.minWords) {
      final remaining = exercise.minWords - wordCount;
      suggestions.add(
        'Add $remaining more word${remaining == 1 ? '' : 's'} to reach the suggested ${exercise.minWords} words.',
      );
    }
    for (final phrase in missing) {
      suggestions.add('Try including "$phrase" to cover a key detail.');
    }
    if (grammar.hasIssues) {
      final count = grammar.issues.length;
      suggestions.add(
        'Fix $count grammar point${count == 1 ? '' : 's'} using the corrected version below.',
      );
    }
    if (suggestions.isEmpty) {
      suggestions.add(
        'Great job! Your message is polite, clear, and complete.',
      );
    }

    final String summary;
    if (scorePercent >= 85) {
      summary = 'Excellent writing! Your message is clear and complete.';
    } else if (scorePercent >= 65) {
      summary = 'Good effort — a few small fixes will make it stronger.';
    } else if (scorePercent >= 40) {
      summary = 'Nice start. Add more detail and review the tips below.';
    } else {
      summary =
          'Keep practicing. Use the model answer for ideas and try again.';
    }

    return WritingFeedback(
      exerciseId: exercise.id,
      scorePercent: scorePercent,
      grammarResult: grammar,
      matchedKeyPhrases: List<String>.unmodifiable(matched),
      missingKeyPhrases: List<String>.unmodifiable(missing),
      wordCount: wordCount,
      sentenceCount: sentenceCount,
      suggestions: List<String>.unmodifiable(suggestions),
      summary: summary,
    );
  }
}
