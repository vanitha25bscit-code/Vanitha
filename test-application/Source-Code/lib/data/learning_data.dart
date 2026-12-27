import 'package:flutter/foundation.dart';

@immutable
class VocabularyWord {
  const VocabularyWord({
    required this.id,
    required this.word,
    required this.phonetic,
    required this.partOfSpeech,
    required this.meaning,
    required this.example,
    required this.category,
  });

  final String id;
  final String word;
  final String phonetic;
  final String partOfSpeech;
  final String meaning;
  final String example;
  final String category;
}

@immutable
class CommonSentence {
  const CommonSentence({
    required this.id,
    required this.sentence,
    required this.category,
    required this.context,
    required this.tone,
  });

  final String id;
  final String sentence;
  final String category;
  final String context;
  final String tone;
}

/// Curated Daily English Words & Common Sentences for college & young adults.
const List<VocabularyWord> dailyVocabularyWords = [
  VocabularyWord(
    id: 'w_articulate',
    word: 'Articulate',
    phonetic: '/ɑːrˈtɪk.jʊ.lət/',
    partOfSpeech: 'Adjective',
    meaning: 'Able to express thoughts and ideas clearly and effectively.',
    example: 'She was very articulate during her internship interview.',
    category: 'Interview',
  ),
  VocabularyWord(
    id: 'w_confirm',
    word: 'Confirm',
    phonetic: '/kənˈfɜːrm/',
    partOfSpeech: 'Verb',
    meaning: 'To state or verify that an arrangement or detail is true.',
    example: 'I am calling to confirm our meeting scheduled for Tuesday.',
    category: 'Telephone',
  ),
  VocabularyWord(
    id: 'w_collaborate',
    word: 'Collaborate',
    phonetic: '/kəˈlæb.ə.reɪt/',
    partOfSpeech: 'Verb',
    meaning: 'To work jointly with others on a shared task or goal.',
    example: 'Our design and engineering teams collaborate closely.',
    category: 'Office',
  ),
  VocabularyWord(
    id: 'w_courteous',
    word: 'Courteous',
    phonetic: '/ˈkɜːr.ti.əs/',
    partOfSpeech: 'Adjective',
    meaning: 'Polite, respectful, and considerate in manner.',
    example: 'A courteous greeting sets a positive tone on any call.',
    category: 'Telephone',
  ),
  VocabularyWord(
    id: 'w_clarify',
    word: 'Clarify',
    phonetic: '/ˈklær.ɪ.faɪ/',
    partOfSpeech: 'Verb',
    meaning: 'To make a statement or situation clearer and easier to understand.',
    example: 'Could you clarify the deadline for the final presentation?',
    category: 'College',
  ),
  VocabularyWord(
    id: 'w_concise',
    word: 'Concise',
    phonetic: '/kənˈsaɪs/',
    partOfSpeech: 'Adjective',
    meaning: 'Giving a lot of information clearly in just a few words.',
    example: 'Leave a concise voicemail with your name and number.',
    category: 'Office',
  ),
  VocabularyWord(
    id: 'w_available',
    word: 'Available',
    phonetic: '/əˈveɪ.lə.bəl/',
    partOfSpeech: 'Adjective',
    meaning: 'Free to meet, speak, or assist at a given time.',
    example: 'Are you available for a quick call this afternoon?',
    category: 'Telephone',
  ),
  VocabularyWord(
    id: 'w_reschedule',
    word: 'Reschedule',
    phonetic: '/ˌriːˈskedʒ.uːl/',
    partOfSpeech: 'Verb',
    meaning: 'To change the date or time of a planned event.',
    example: 'May I reschedule our appointment to Thursday morning?',
    category: 'Telephone',
  ),
  VocabularyWord(
    id: 'w_initiative',
    word: 'Initiative',
    phonetic: '/ɪˈnɪʃ.ə.tɪv/',
    partOfSpeech: 'Noun',
    meaning: 'The ability to act independently and solve problems proactively.',
    example: 'Employers value graduates who show strong initiative.',
    category: 'Interview',
  ),
  VocabularyWord(
    id: 'w_reliable',
    word: 'Reliable',
    phonetic: '/rɪˈlaɪ.ə.bəl/',
    partOfSpeech: 'Adjective',
    meaning: 'Consistently dependable and trustworthy.',
    example: 'He is a reliable partner for group assignments.',
    category: 'College',
  ),
  VocabularyWord(
    id: 'w_exchange',
    word: 'Exchange',
    phonetic: '/ɪksˈtʃeɪndʒ/',
    partOfSpeech: 'Verb',
    meaning: 'To return an item in order to receive another size or model.',
    example: 'I would like to exchange this jacket for a medium.',
    category: 'Shopping',
  ),
  VocabularyWord(
    id: 'w_fluent',
    word: 'Fluent',
    phonetic: '/ˈfluː.ənt/',
    partOfSpeech: 'Adjective',
    meaning: 'Able to speak or write a language smoothly and naturally.',
    example: 'Daily speaking practice helps you become more fluent.',
    category: 'Daily Life',
  ),
  VocabularyWord(
    id: 'w_appreciate',
    word: 'Appreciate',
    phonetic: '/əˈpriː.ʃi.eɪt/',
    partOfSpeech: 'Verb',
    meaning: 'To recognize the value of something and feel grateful.',
    example: 'I really appreciate you taking the time to explain that.',
    category: 'Daily Life',
  ),
  VocabularyWord(
    id: 'w_feedback',
    word: 'Feedback',
    phonetic: '/ˈfiːd.bæk/',
    partOfSpeech: 'Noun',
    meaning: 'Helpful comments about performance used to improve.',
    example: 'Thank you for the constructive feedback on my draft.',
    category: 'College',
  ),
  VocabularyWord(
    id: 'w_warranty',
    word: 'Warranty',
    phonetic: '/ˈwɔːr.ən.ti/',
    partOfSpeech: 'Noun',
    meaning: 'A written guarantee promising repair or replacement.',
    example: 'Does this laptop include a one-year warranty?',
    category: 'Shopping',
  ),
  VocabularyWord(
    id: 'w_compose',
    word: 'Composed',
    phonetic: '/kəmˈpoʊzd/',
    partOfSpeech: 'Adjective',
    meaning: 'Calm and in control of your feelings and voice.',
    example: 'Stay composed even when you receive a difficult question.',
    category: 'Interview',
  ),
];

const List<CommonSentence> commonEnglishSentences = [
  CommonSentence(
    id: 's_1',
    sentence: 'Could you please repeat that a little more slowly?',
    category: 'Telephone',
    context: 'When you miss a name, number, or instruction.',
    tone: 'Polite',
  ),
  CommonSentence(
    id: 's_2',
    sentence: 'Thank you for taking my call today.',
    category: 'Telephone',
    context: 'At the opening or end of a professional phone call.',
    tone: 'Formal',
  ),
  CommonSentence(
    id: 's_3',
    sentence: 'May I put you on hold for just a moment?',
    category: 'Telephone',
    context: 'Always ask before pausing a conversation.',
    tone: 'Formal',
  ),
  CommonSentence(
    id: 's_4',
    sentence: 'I am calling to follow up on my previous message.',
    category: 'Telephone',
    context: 'Checking back politely after no reply.',
    tone: 'Formal',
  ),
  CommonSentence(
    id: 's_5',
    sentence: 'I am excited to contribute my skills to your team.',
    category: 'Interview',
    context: 'Closing or explaining why you applied.',
    tone: 'Confident',
  ),
  CommonSentence(
    id: 's_6',
    sentence: 'One project I am particularly proud of is...',
    category: 'Interview',
    context: 'Introducing a concrete achievement.',
    tone: 'Professional',
  ),
  CommonSentence(
    id: 's_7',
    sentence: 'Could you tell me more about the next steps in the process?',
    category: 'Interview',
    context: 'Smart closing question for an interviewer.',
    tone: 'Formal',
  ),
  CommonSentence(
    id: 's_8',
    sentence: 'I will share an updated status summary before 5:00 PM.',
    category: 'Office',
    context: 'Setting clear expectations with a colleague or lead.',
    tone: 'Professional',
  ),
  CommonSentence(
    id: 's_9',
    sentence: 'Do you have a few minutes to review this together?',
    category: 'Office',
    context: 'Inviting quick collaboration respectfully.',
    tone: 'Polite',
  ),
  CommonSentence(
    id: 's_10',
    sentence: 'Excuse me, could you help me find a medium size?',
    category: 'Shopping',
    context: 'Asking a store assistant for help.',
    tone: 'Polite',
  ),
  CommonSentence(
    id: 's_11',
    sentence: 'What is the return policy if it does not fit?',
    category: 'Shopping',
    context: 'Before completing a purchase.',
    tone: 'Practical',
  ),
  CommonSentence(
    id: 's_12',
    sentence: 'Is there a student discount available on this item?',
    category: 'Shopping',
    context: 'Useful for college students shopping in-store.',
    tone: 'Polite',
  ),
  CommonSentence(
    id: 's_13',
    sentence: 'Good morning, Professor. May I ask about the assignment?',
    category: 'College',
    context: 'Starting an academic question respectfully.',
    tone: 'Respectful',
  ),
  CommonSentence(
    id: 's_14',
    sentence: 'Let us divide the slides equally before tomorrow.',
    category: 'College',
    context: 'Coordinating a group presentation.',
    tone: 'Friendly',
  ),
  CommonSentence(
    id: 's_15',
    sentence: 'Could you give me feedback on how to improve this?',
    category: 'College',
    context: 'Inviting constructive guidance.',
    tone: 'Respectful',
  ),
  CommonSentence(
    id: 's_16',
    sentence: 'How has your week been going so far?',
    category: 'Daily Life',
    context: 'Natural conversation opener with friends or peers.',
    tone: 'Friendly',
  ),
  CommonSentence(
    id: 's_17',
    sentence: 'That sounds wonderful — count me in!',
    category: 'Daily Life',
    context: 'Enthusiastically accepting a casual plan.',
    tone: 'Casual',
  ),
  CommonSentence(
    id: 's_18',
    sentence: 'I really appreciate your patience and support.',
    category: 'Daily Life',
    context: 'Expressing sincere gratitude.',
    tone: 'Warm',
  ),
];

VocabularyWord dailyVocabularyWord(DateTime date) {
  final index =
      (date.year + date.month * 31 + date.day) % dailyVocabularyWords.length;
  return dailyVocabularyWords[index];
}

VocabularyWord? findWordById(String id) {
  for (final word in dailyVocabularyWords) {
    if (word.id == id) return word;
  }
  return null;
}

const List<String> commonSentenceCategories = [
  'All',
  'Telephone',
  'Interview',
  'Office',
  'College',
  'Shopping',
  'Daily Life',
];
