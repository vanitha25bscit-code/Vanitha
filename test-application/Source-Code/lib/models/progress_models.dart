import 'package:flutter/foundation.dart';

@immutable
class PracticeRecord {
  const PracticeRecord({
    required this.topicId,
    required this.topicTitle,
    required this.correctCount,
    required this.totalCount,
    required this.completedAtIso,
  }) : assert(correctCount >= 0),
       assert(totalCount > 0),
       assert(correctCount <= totalCount);

  final String topicId;
  final String topicTitle;
  final int correctCount;
  final int totalCount;
  final String completedAtIso;

  double get score => correctCount / totalCount;

  Map<String, dynamic> toJson() => {
        'topicId': topicId,
        'topicTitle': topicTitle,
        'correctCount': correctCount,
        'totalCount': totalCount,
        'completedAtIso': completedAtIso,
      };

  factory PracticeRecord.fromJson(Map<String, dynamic> json) {
    final total = _readInt(json['totalCount'], fallback: 1);
    final correct = _readInt(json['correctCount'], fallback: 0);
    return PracticeRecord(
      topicId: _readString(json['topicId']),
      topicTitle: _readString(json['topicTitle']),
      correctCount: correct.clamp(0, total),
      totalCount: total < 1 ? 1 : total,
      completedAtIso: _readString(
        json['completedAtIso'],
        fallback: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PracticeRecord &&
          other.topicId == topicId &&
          other.topicTitle == topicTitle &&
          other.correctCount == correctCount &&
          other.totalCount == totalCount &&
          other.completedAtIso == completedAtIso;

  @override
  int get hashCode =>
      Object.hash(topicId, topicTitle, correctCount, totalCount, completedAtIso);

  static int _readInt(Object? value, {required int fallback}) =>
      value is int ? value : fallback;

  static String _readString(Object? value, {String fallback = ''}) =>
      value is String && value.isNotEmpty ? value : fallback;
}

@immutable
class ChatMessage {
  const ChatMessage({
    required this.isUser,
    required this.text,
    required this.timestampIso,
    this.coachingTip,
  });

  final bool isUser;
  final String text;
  final String timestampIso;
  final String? coachingTip;

  Map<String, dynamic> toJson() => {
        'isUser': isUser,
        'text': text,
        'timestampIso': timestampIso,
        if (coachingTip != null) 'coachingTip': coachingTip,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      isUser: json['isUser'] == true,
      text: (json['text'] as String?) ?? '',
      timestampIso: (json['timestampIso'] as String?) ??
          DateTime.now().toUtc().toIso8601String(),
      coachingTip: json['coachingTip'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatMessage &&
          other.isUser == isUser &&
          other.text == text &&
          other.timestampIso == timestampIso &&
          other.coachingTip == coachingTip;

  @override
  int get hashCode => Object.hash(isUser, text, timestampIso, coachingTip);
}

@immutable
class ConversationSession {
  const ConversationSession({
    required this.id,
    required this.scenarioId,
    required this.title,
    required this.messages,
    required this.updatedAtIso,
  });

  final String id;
  final String scenarioId;
  final String title;
  final List<ChatMessage> messages;
  final String updatedAtIso;

  int get userTurnCount => messages.where((m) => m.isUser).length;

  Map<String, dynamic> toJson() => {
        'id': id,
        'scenarioId': scenarioId,
        'title': title,
        'messages': messages.map((m) => m.toJson()).toList(),
        'updatedAtIso': updatedAtIso,
      };

  factory ConversationSession.fromJson(Map<String, dynamic> json) {
    final rawMessages = json['messages'];
    final messages = <ChatMessage>[];
    if (rawMessages is List) {
      for (final item in rawMessages) {
        if (item is Map<String, dynamic>) {
          messages.add(ChatMessage.fromJson(item));
        } else if (item is Map) {
          messages.add(ChatMessage.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    return ConversationSession(
      id: (json['id'] as String?) ?? '',
      scenarioId: (json['scenarioId'] as String?) ?? 'voice_free',
      title: (json['title'] as String?) ?? 'Voice Conversation',
      messages: List<ChatMessage>.unmodifiable(messages),
      updatedAtIso: (json['updatedAtIso'] as String?) ??
          DateTime.now().toUtc().toIso8601String(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConversationSession &&
          other.id == id &&
          other.scenarioId == scenarioId &&
          other.title == title &&
          other.updatedAtIso == updatedAtIso &&
          other.messages.length == messages.length;

  @override
  int get hashCode =>
      Object.hash(id, scenarioId, title, updatedAtIso, messages.length);
}

@immutable
class UserProgress {
  const UserProgress({
    this.completedTopicIds = const <String>{},
    this.learnedPhraseIds = const <String>{},
    this.bookmarkedPhraseIds = const <String>{},
    this.practicedPhraseIds = const <String>{},
    this.learnedWordIds = const <String>{},
    this.bookmarkedWordIds = const <String>{},
    this.topicNotes = const <String, String>{},
    this.practiceHistory = const <PracticeRecord>[],
    this.conversationHistory = const <ConversationSession>[],
    this.writingScores = const <String, int>{},
    this.studyDates = const <String>{},
    this.dailyGoalName = 'regular',
    this.themeModeName = 'system',
    this.speechRate = 0.48,
  });

  final Set<String> completedTopicIds;
  final Set<String> learnedPhraseIds;
  final Set<String> bookmarkedPhraseIds;
  final Set<String> practicedPhraseIds;
  final Set<String> learnedWordIds;
  final Set<String> bookmarkedWordIds;
  final Map<String, String> topicNotes;
  final List<PracticeRecord> practiceHistory;
  final List<ConversationSession> conversationHistory;
  final Map<String, int> writingScores;
  final Set<String> studyDates;
  final String themeModeName;
  final double speechRate;
  final String dailyGoalName;

  static const supportedThemeModes = <String>{'system', 'light', 'dark'};
  static const supportedDailyGoals = <String>{'light', 'regular', 'focused'};
  static const storageKey = 'calloralang_progress_v1';

  factory UserProgress.empty() => const UserProgress();

  bool isTopicCompleted(String topicId) => completedTopicIds.contains(topicId);

  bool isPhraseLearned(String phraseId) => learnedPhraseIds.contains(phraseId);

  bool isPhraseBookmarked(String phraseId) =>
      bookmarkedPhraseIds.contains(phraseId);

  bool isPhrasePracticed(String phraseId) =>
      practicedPhraseIds.contains(phraseId);

  bool isWordLearned(String wordId) => learnedWordIds.contains(wordId);

  bool isWordBookmarked(String wordId) => bookmarkedWordIds.contains(wordId);

  String noteFor(String topicId) => topicNotes[topicId] ?? '';

  int writingScoreFor(String exerciseId) => writingScores[exerciseId] ?? 0;

  int get dailyTopicGoal => switch (dailyGoalName) {
        'light' => 1,
        'focused' => 2,
        _ => 1,
      };

  int get dailyWordGoal => switch (dailyGoalName) {
        'light' => 2,
        'focused' => 5,
        _ => 3,
      };

  int get dailySpeakingGoal => switch (dailyGoalName) {
        'light' => 1,
        'focused' => 3,
        _ => 2,
      };

  String get dailyGoalSummary =>
      '$dailyTopicGoal topic${dailyTopicGoal == 1 ? '' : 's'} · '
      '$dailyWordGoal new words · '
      '$dailySpeakingGoal spoken phrase${dailySpeakingGoal == 1 ? '' : 's'} per day';

  static String dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static DateTime _dayOnly(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);

  bool studiedOn(DateTime date) => studyDates.contains(dateKey(date));

  /// Consecutive study days ending today (or yesterday if today is not logged).
  int currentStreak({DateTime? today}) {
    if (studyDates.isEmpty) return 0;
    var cursor = _dayOnly(today ?? DateTime.now());
    if (!studyDates.contains(dateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!studyDates.contains(dateKey(cursor))) return 0;
    }
    var count = 0;
    while (studyDates.contains(dateKey(cursor))) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  int get longestStreak {
    final days = studyDates
        .map((key) => DateTime.tryParse('${key}T00:00:00Z'))
        .whereType<DateTime>()
        .toList()
      ..sort();
    if (days.isEmpty) return 0;
    var longest = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      if (days[i].difference(days[i - 1]).inDays == 1) {
        run++;
        if (run > longest) longest = run;
      } else {
        run = 1;
      }
    }
    return longest;
  }

  UserProgress markStudyDay(DateTime date) {
    final key = dateKey(date);
    if (studyDates.contains(key)) return this;
    final next = Set<String>.from(studyDates)..add(key);
    return copyWith(studyDates: next);
  }

  int get completedTopicsCount => completedTopicIds.length;

  int get learnedPhrasesCount => learnedPhraseIds.length;

  int get bookmarkedPhrasesCount => bookmarkedPhraseIds.length;

  int get practicedPhrasesCount => practicedPhraseIds.length;

  int get learnedWordsCount => learnedWordIds.length;

  int get bookmarkedWordsCount => bookmarkedWordIds.length;

  int get practiceSessionsCount => practiceHistory.length;

  int get conversationSessionsCount => conversationHistory.length;

  int get completedWritingCount =>
      writingScores.values.where((score) => score > 0).length;

  UserProgress copyWith({
    Set<String>? completedTopicIds,
    Set<String>? learnedPhraseIds,
    Set<String>? bookmarkedPhraseIds,
    Set<String>? practicedPhraseIds,
    Set<String>? learnedWordIds,
    Set<String>? bookmarkedWordIds,
    Map<String, String>? topicNotes,
    List<PracticeRecord>? practiceHistory,
    List<ConversationSession>? conversationHistory,
    Map<String, int>? writingScores,
    Set<String>? studyDates,
    String? themeModeName,
    double? speechRate,
    String? dailyGoalName,
  }) {
    return UserProgress(
      completedTopicIds: completedTopicIds ?? this.completedTopicIds,
      learnedPhraseIds: learnedPhraseIds ?? this.learnedPhraseIds,
      bookmarkedPhraseIds: bookmarkedPhraseIds ?? this.bookmarkedPhraseIds,
      practicedPhraseIds: practicedPhraseIds ?? this.practicedPhraseIds,
      learnedWordIds: learnedWordIds ?? this.learnedWordIds,
      bookmarkedWordIds: bookmarkedWordIds ?? this.bookmarkedWordIds,
      topicNotes: topicNotes ?? this.topicNotes,
      practiceHistory: practiceHistory ?? this.practiceHistory,
      conversationHistory: conversationHistory ?? this.conversationHistory,
      writingScores: writingScores ?? this.writingScores,
      studyDates: studyDates ?? this.studyDates,
      themeModeName: themeModeName ?? this.themeModeName,
      speechRate: speechRate ?? this.speechRate,
      dailyGoalName: dailyGoalName ?? this.dailyGoalName,
    );
  }

  UserProgress toggleTopicCompleted(String topicId) {
    final next = Set<String>.from(completedTopicIds);
    if (!next.remove(topicId)) next.add(topicId);
    return copyWith(completedTopicIds: next);
  }

  UserProgress markTopicComplete(String topicId) {
    if (completedTopicIds.contains(topicId)) return this;
    final next = Set<String>.from(completedTopicIds)..add(topicId);
    return copyWith(completedTopicIds: next);
  }

  UserProgress togglePhraseLearned(String phraseId) {
    final next = Set<String>.from(learnedPhraseIds);
    if (!next.remove(phraseId)) next.add(phraseId);
    return copyWith(learnedPhraseIds: next);
  }

  UserProgress togglePhraseBookmarked(String phraseId) {
    final next = Set<String>.from(bookmarkedPhraseIds);
    if (!next.remove(phraseId)) next.add(phraseId);
    return copyWith(bookmarkedPhraseIds: next);
  }

  UserProgress markPhrasePracticed(String phraseId) {
    if (practicedPhraseIds.contains(phraseId)) return this;
    final next = Set<String>.from(practicedPhraseIds)..add(phraseId);
    return copyWith(practicedPhraseIds: next);
  }

  UserProgress toggleWordLearned(String wordId) {
    final next = Set<String>.from(learnedWordIds);
    if (!next.remove(wordId)) next.add(wordId);
    return copyWith(learnedWordIds: next);
  }

  UserProgress toggleWordBookmarked(String wordId) {
    final next = Set<String>.from(bookmarkedWordIds);
    if (!next.remove(wordId)) next.add(wordId);
    return copyWith(bookmarkedWordIds: next);
  }

  UserProgress saveNote(String topicId, String note) {
    final trimmed = note.trim();
    final next = Map<String, String>.from(topicNotes);
    if (trimmed.isEmpty) {
      next.remove(topicId);
    } else {
      next[topicId] = note;
    }
    return copyWith(topicNotes: next);
  }

  UserProgress addPracticeRecord(PracticeRecord record) {
    final next = <PracticeRecord>[record, ...practiceHistory];
    if (next.length > 30) next.removeRange(30, next.length);
    return copyWith(practiceHistory: next);
  }

  UserProgress upsertConversationSession(ConversationSession session) {
    final filtered =
        conversationHistory.where((item) => item.id != session.id).toList();
    final next = <ConversationSession>[session, ...filtered];
    if (next.length > 25) next.removeRange(25, next.length);
    return copyWith(conversationHistory: List<ConversationSession>.unmodifiable(next));
  }

  UserProgress deleteConversationSession(String sessionId) {
    final next = conversationHistory
        .where((item) => item.id != sessionId)
        .toList(growable: false);
    return copyWith(conversationHistory: next);
  }

  UserProgress saveWritingScore(String exerciseId, int score) {
    final clamped = score.clamp(0, 100).toInt();
    if (clamped <= writingScoreFor(exerciseId)) return this;
    final next = Map<String, int>.from(writingScores)..[exerciseId] = clamped;
    return copyWith(writingScores: next);
  }

  UserProgress clearLearnerData() {
    return copyWith(
      completedTopicIds: const <String>{},
      learnedPhraseIds: const <String>{},
      bookmarkedPhraseIds: const <String>{},
      practicedPhraseIds: const <String>{},
      learnedWordIds: const <String>{},
      bookmarkedWordIds: const <String>{},
      topicNotes: const <String, String>{},
      practiceHistory: const <PracticeRecord>[],
      conversationHistory: const <ConversationSession>[],
      writingScores: const <String, int>{},
      studyDates: const <String>{},
    );
  }

  Map<String, dynamic> toJson() => {
        'completedTopicIds': completedTopicIds.toList()..sort(),
        'learnedPhraseIds': learnedPhraseIds.toList()..sort(),
        'bookmarkedPhraseIds': bookmarkedPhraseIds.toList()..sort(),
        'practicedPhraseIds': practicedPhraseIds.toList()..sort(),
        'learnedWordIds': learnedWordIds.toList()..sort(),
        'bookmarkedWordIds': bookmarkedWordIds.toList()..sort(),
        'topicNotes': topicNotes,
        'practiceHistory':
            practiceHistory.map((record) => record.toJson()).toList(),
        'conversationHistory':
            conversationHistory.map((session) => session.toJson()).toList(),
        'writingScores': writingScores,
        'studyDates': studyDates.toList()..sort(),
        'themeModeName': themeModeName,
        'speechRate': speechRate,
        'dailyGoalName': dailyGoalName,
      };

  factory UserProgress.fromJson(Map<String, dynamic> json) {
    final themeName = json['themeModeName'];
    final dailyGoal = json['dailyGoalName'];
    final rawRate = json['speechRate'];
    final speechRate = rawRate is num
        ? rawRate.toDouble().clamp(0.25, 0.75)
        : 0.48;
    final notes = <String, String>{};
    final rawNotes = json['topicNotes'];
    if (rawNotes is Map) {
      rawNotes.forEach((key, value) {
        if (key is String && value is String && value.isNotEmpty) {
          notes[key] = value;
        }
      });
    }
    return UserProgress(
      completedTopicIds: _readStringSet(json['completedTopicIds']),
      learnedPhraseIds: _readStringSet(json['learnedPhraseIds']),
      bookmarkedPhraseIds: _readStringSet(json['bookmarkedPhraseIds']),
      practicedPhraseIds: _readStringSet(json['practicedPhraseIds']),
      learnedWordIds: _readStringSet(json['learnedWordIds']),
      bookmarkedWordIds: _readStringSet(json['bookmarkedWordIds']),
      topicNotes: notes,
      practiceHistory: _readRecords(json['practiceHistory']),
      conversationHistory: _readConversations(json['conversationHistory']),
      writingScores: _readWritingScores(json['writingScores']),
      studyDates: _readStringSet(json['studyDates']),
      dailyGoalName:
          dailyGoal is String && supportedDailyGoals.contains(dailyGoal)
              ? dailyGoal
              : 'regular',
      themeModeName:
          themeName is String && supportedThemeModes.contains(themeName)
              ? themeName
              : 'system',
      speechRate: speechRate,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProgress &&
          _sameSet(other.completedTopicIds, completedTopicIds) &&
          _sameSet(other.learnedPhraseIds, learnedPhraseIds) &&
          _sameSet(other.bookmarkedPhraseIds, bookmarkedPhraseIds) &&
          _sameSet(other.practicedPhraseIds, practicedPhraseIds) &&
          _sameSet(other.learnedWordIds, learnedWordIds) &&
          _sameSet(other.bookmarkedWordIds, bookmarkedWordIds) &&
          _sameMap(other.topicNotes, topicNotes) &&
          _sameList(other.practiceHistory, practiceHistory) &&
          _sameList(other.conversationHistory, conversationHistory) &&
          _sameIntMap(other.writingScores, writingScores) &&
          _sameSet(other.studyDates, studyDates) &&
          other.dailyGoalName == dailyGoalName &&
          other.themeModeName == themeModeName &&
          (other.speechRate - speechRate).abs() < 0.0001;

  @override
  int get hashCode => Object.hash(
        Object.hashAll(completedTopicIds),
        Object.hashAll(learnedPhraseIds),
        Object.hashAll(bookmarkedPhraseIds),
        Object.hashAll(practicedPhraseIds),
        Object.hashAll(learnedWordIds),
        Object.hashAll(bookmarkedWordIds),
        Object.hashAll(topicNotes.entries),
        Object.hashAll(practiceHistory),
        Object.hashAll(conversationHistory),
        Object.hashAll(writingScores.entries),
        Object.hashAll(studyDates),
        dailyGoalName,
        themeModeName,
        speechRate,
      );

  static Set<String> _readStringSet(Object? value) {
    if (value is! List) return const <String>{};
    return value.whereType<String>().toSet();
  }

  static List<PracticeRecord> _readRecords(Object? value) {
    if (value is! List) return const <PracticeRecord>[];
    final records = <PracticeRecord>[];
    for (final item in value) {
      if (item is Map<String, dynamic>) {
        records.add(PracticeRecord.fromJson(item));
      } else if (item is Map) {
        records.add(PracticeRecord.fromJson(Map<String, dynamic>.from(item)));
      }
    }
    return List<PracticeRecord>.unmodifiable(records);
  }

  static List<ConversationSession> _readConversations(Object? value) {
    if (value is! List) return const <ConversationSession>[];
    final sessions = <ConversationSession>[];
    for (final item in value) {
      if (item is Map<String, dynamic>) {
        sessions.add(ConversationSession.fromJson(item));
      } else if (item is Map) {
        sessions
            .add(ConversationSession.fromJson(Map<String, dynamic>.from(item)));
      }
    }
    return List<ConversationSession>.unmodifiable(sessions);
  }

  static Map<String, int> _readWritingScores(Object? value) {
    if (value is! Map) return const <String, int>{};
    final scores = <String, int>{};
    value.forEach((key, rawScore) {
      if (key is String && key.isNotEmpty && rawScore is num) {
        scores[key] = rawScore.round().clamp(0, 100).toInt();
      }
    });
    return scores;
  }

  static bool _sameSet(Set<String> a, Set<String> b) {
    if (a.length != b.length) return false;
    return a.every(b.contains);
  }

  static bool _sameMap(Map<String, String> a, Map<String, String> b) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }

  static bool _sameIntMap(Map<String, int> a, Map<String, int> b) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }

  static bool _sameList<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
