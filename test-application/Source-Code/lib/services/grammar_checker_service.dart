import 'package:flutter/foundation.dart';

@immutable
class GrammarIssue {
  const GrammarIssue({
    required this.original,
    required this.suggestion,
    required this.explanation,
  });

  final String original;
  final String suggestion;
  final String explanation;
}

@immutable
class GrammarCheckResult {
  const GrammarCheckResult({
    required this.originalText,
    required this.correctedText,
    required this.issues,
  });

  final String originalText;
  final String correctedText;
  final List<GrammarIssue> issues;

  bool get hasIssues => issues.isNotEmpty;
}

/// On-device English grammar correction engine providing corrected sentences
/// and simple, beginner-friendly explanations.
///
/// Runs 100% offline with zero API keys.
abstract final class GrammarCheckerService {
  static final List<_GrammarRule> _rules = [
    _GrammarRule(
      pattern: RegExp(r'\bi\b'),
      replacement: 'I',
      explanation: 'Always capitalize the pronoun "I" in English.',
      caseSensitive: true,
    ),
    _GrammarRule(
      pattern: RegExp(r"\b(he|she|it)\s+don't\b", caseSensitive: false),
      replacementFn: (m) => "${m.group(1)} doesn't",
      explanation: 'Use "doesn\'t" (not "don\'t") with he, she, or it.',
    ),
    _GrammarRule(
      pattern: RegExp(r"\b(he|she|it)\s+have\b", caseSensitive: false),
      replacementFn: (m) => '${m.group(1)} has',
      explanation: 'Use "has" (not "have") with he, she, or it.',
    ),
    _GrammarRule(
      pattern: RegExp(r"\b(he|she|it)\s+go\b", caseSensitive: false),
      replacementFn: (m) => '${m.group(1)} goes',
      explanation: 'Add "-es" to "go" with he, she, or it in present tense.',
    ),
    _GrammarRule(
      pattern: RegExp(r"\b(he|she|it)\s+are\b", caseSensitive: false),
      replacementFn: (m) => '${m.group(1)} is',
      explanation: 'Use "is" with he, she, or it.',
    ),
    _GrammarRule(
      pattern: RegExp(r'\bi\s+is\b', caseSensitive: false),
      replacement: 'I am',
      explanation: 'Always pair "I" with "am" in the present tense.',
    ),
    _GrammarRule(
      pattern: RegExp(r'\b(you|we|they)\s+is\b', caseSensitive: false),
      replacementFn: (m) => '${m.group(1)} are',
      explanation: 'Use "are" with you, we, and they.',
    ),
    _GrammarRule(
      pattern: RegExp(r"\bdidn't\s+went\b", caseSensitive: false),
      replacement: "didn't go",
      explanation: 'After "didn\'t", use the base verb ("go"), not past tense ("went").',
    ),
    _GrammarRule(
      pattern: RegExp(r"\bdidn't\s+ate\b", caseSensitive: false),
      replacement: "didn't eat",
      explanation: 'After "didn\'t", use the base verb ("eat").',
    ),
    _GrammarRule(
      pattern: RegExp(r"\bdidn't\s+saw\b", caseSensitive: false),
      replacement: "didn't see",
      explanation: 'After "didn\'t", use the base verb ("see").',
    ),
    _GrammarRule(
      pattern: RegExp(r'\bmore\s+better\b', caseSensitive: false),
      replacement: 'better',
      explanation: '"Better" is already comparative, so do not add "more".',
    ),
    _GrammarRule(
      pattern: RegExp(r'\bcan\s+able\s+to\b', caseSensitive: false),
      replacement: 'can',
      explanation: 'Use either "can" or "am able to", not both together.',
    ),
    _GrammarRule(
      pattern: RegExp(r'\breturn\s+back\b', caseSensitive: false),
      replacement: 'return',
      explanation: '"Return" already means "go back", so "back" is unnecessary.',
    ),
    _GrammarRule(
      pattern: RegExp(r'\brepeat\s+again\b', caseSensitive: false),
      replacement: 'repeat',
      explanation: '"Repeat" already means "say again", so "again" is not needed.',
    ),
    _GrammarRule(
      pattern: RegExp(r'\bdiscuss\s+about\b', caseSensitive: false),
      replacement: 'discuss',
      explanation: 'Do not use "about" directly after "discuss".',
    ),
    _GrammarRule(
      pattern: RegExp(r'\bgood\s+in\b', caseSensitive: false),
      replacement: 'good at',
      explanation: 'Use "good at" when talking about a skill or subject.',
    ),
    _GrammarRule(
      pattern: RegExp(r'\bmarried\s+with\b', caseSensitive: false),
      replacement: 'married to',
      explanation: 'Use "married to" someone in standard English.',
    ),
    _GrammarRule(
      pattern: RegExp(r'\b(i)\s+am\s+agree\b', caseSensitive: false),
      replacement: 'I agree',
      explanation: '"Agree" is a verb, so say "I agree" instead of "I am agree".',
    ),
    _GrammarRule(
      pattern: RegExp(r'\bvery\s+much\s+good\b', caseSensitive: false),
      replacement: 'very good',
      explanation: 'Say "very good" instead of "very much good".',
    ),
    _GrammarRule(
      pattern: RegExp(r'\ba\s+([aeiou][a-z]*)', caseSensitive: false),
      replacementFn: (m) => 'an ${m.group(1)}',
      explanation: 'Use "an" before words that start with a vowel sound.',
    ),
  ];

  static GrammarCheckResult check(String input) {
    final original = input.trim();
    if (original.isEmpty) {
      return const GrammarCheckResult(
        originalText: '',
        correctedText: '',
        issues: [],
      );
    }

    var text = original.replaceAll(RegExp(r'\s{2,}'), ' ');
    final issues = <GrammarIssue>[];

    for (final rule in _rules) {
      final matches = rule.pattern.allMatches(text).toList();
      if (matches.isEmpty) continue;
      for (final match in matches) {
        final found = match.group(0)!;
        final replaced = rule.replacementFn != null
            ? rule.replacementFn!(match)
            : rule.replacement!;
        if (found == replaced) continue;
        // Skip "a university/user/one" vowel-letter exceptions.
        if (rule.explanation.startsWith('Use "an"')) {
          final nextWord = (match.group(1) ?? '').toLowerCase();
          if (nextWord.startsWith('uni') ||
              nextWord.startsWith('use') ||
              nextWord.startsWith('one') ||
              nextWord.startsWith('eu')) {
            continue;
          }
        }
        issues.add(
          GrammarIssue(
            original: found,
            suggestion: replaced,
            explanation: rule.explanation,
          ),
        );
        text = text.replaceFirst(found, replaced);
      }
    }

    if (text.isNotEmpty) {
      final first = text[0];
      if (first != first.toUpperCase()) {
        text = first.toUpperCase() + text.substring(1);
        issues.add(
          const GrammarIssue(
            original: 'lowercase start',
            suggestion: 'Capital letter',
            explanation: 'Start every sentence with a capital letter.',
          ),
        );
      }
      if (!RegExp(r'[.!?]$').hasMatch(text)) {
        text = '$text.';
        issues.add(
          const GrammarIssue(
            original: 'no ending mark',
            suggestion: 'Add "."',
            explanation: 'End a sentence with a full stop, question mark, or exclamation mark.',
          ),
        );
      }
    }

    return GrammarCheckResult(
      originalText: original,
      correctedText: text,
      issues: List<GrammarIssue>.unmodifiable(issues),
    );
  }
}

class _GrammarRule {
  const _GrammarRule({
    required this.pattern,
    required this.explanation,
    this.replacement,
    this.replacementFn,
    this.caseSensitive = false,
  });

  final RegExp pattern;
  final String explanation;
  final String? replacement;
  final String Function(Match match)? replacementFn;
  final bool caseSensitive;
}
