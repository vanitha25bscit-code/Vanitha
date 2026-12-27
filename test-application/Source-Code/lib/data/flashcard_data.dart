import 'package:flutter/foundation.dart';

import 'curriculum_data.dart';
import 'learning_data.dart';
import '../models/topic_models.dart';

enum FlashcardKind { vocabulary, phrase }

@immutable
class Flashcard {
  const Flashcard({
    required this.id,
    required this.kind,
    required this.sourceId,
    required this.front,
    required this.hint,
    required this.back,
    required this.example,
    required this.category,
    required this.speechText,
  });

  final String id;
  final FlashcardKind kind;
  final String sourceId;
  final String front;
  final String hint;
  final String back;
  final String example;
  final String category;
  final String speechText;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Flashcard &&
          other.id == id &&
          other.kind == kind &&
          other.sourceId == sourceId &&
          other.front == front &&
          other.hint == hint &&
          other.back == back &&
          other.example == example &&
          other.category == category &&
          other.speechText == speechText;

  @override
  int get hashCode => Object.hash(
        id,
        kind,
        sourceId,
        front,
        hint,
        back,
        example,
        category,
        speechText,
      );
}

Flashcard vocabularyFlashcard(VocabularyWord word) => Flashcard(
      id: 'fc_${word.id}',
      kind: FlashcardKind.vocabulary,
      sourceId: word.id,
      front: word.word,
      hint: '${word.phonetic} · ${word.partOfSpeech}',
      back: word.meaning,
      example: word.example,
      category: word.category,
      speechText: '${word.word}. ${word.meaning}. ${word.example}',
    );

Flashcard phraseFlashcard(PhraseItem phrase) {
  final topic = findTopicById(phrase.topicId);
  return Flashcard(
    id: 'fc_${phrase.id}',
    kind: FlashcardKind.phrase,
    sourceId: phrase.id,
    front: phrase.phrase,
    hint: topic?.title ?? 'Telephone Practice',
    back: phrase.meaning,
    example: phrase.usageContext,
    category: '${phrase.politenessLevel.label} · ${topic?.difficulty ?? 'Everyday'}',
    speechText: '${phrase.phrase}. ${phrase.meaning}',
  );
}

List<Flashcard> get vocabularyFlashcards =>
    dailyVocabularyWords.map(vocabularyFlashcard).toList(growable: false);

List<Flashcard> get phraseFlashcards =>
    allCurriculumPhrases.map(phraseFlashcard).toList(growable: false);

List<Flashcard> savedFlashcards({
  required Set<String> wordIds,
  required Set<String> phraseIds,
}) {
  final cards = <Flashcard>[];
  for (final word in dailyVocabularyWords) {
    if (wordIds.contains(word.id)) cards.add(vocabularyFlashcard(word));
  }
  for (final phrase in allCurriculumPhrases) {
    if (phraseIds.contains(phrase.id)) cards.add(phraseFlashcard(phrase));
  }
  return List<Flashcard>.unmodifiable(cards);
}
