import 'package:equatable/equatable.dart';

enum QuizQuestionType {
  singleChoice('single_choice'),
  multipleChoice('multiple_choice'),
  textInput('text_input'),
  trueFalse('true_false'),
  matching('matching'),
  selfCheck('self_check');

  const QuizQuestionType(this.apiValue);
  final String apiValue;

  static QuizQuestionType fromApi(String? raw) {
    return QuizQuestionType.values.firstWhere(
      (e) => e.apiValue == raw,
      orElse: () => QuizQuestionType.singleChoice,
    );
  }
}

class MatchingPairEntity extends Equatable {
  const MatchingPairEntity({
    required this.left,
    required this.right,
  });

  final String left;
  final String right;

  @override
  List<Object?> get props => [left, right];
}

class LessonExampleEntity extends Equatable {
  const LessonExampleEntity({
    this.title = '',
    this.code = '',
    this.language = '',
    this.explanation = '',
  });

  final String title;
  final String code;
  final String language;
  final String explanation;

  @override
  List<Object?> get props => [title, code, language, explanation];
}

class QuizQuestionEntity extends Equatable {
  const QuizQuestionEntity({
    required this.question,
    this.questionType = QuizQuestionType.singleChoice,
    this.codeSnippet,
    this.imageUrl,
    this.options = const [],
    this.correctOptionIndex,
    this.correctOptionIndices = const [],
    this.correctText,
    this.pairs = const [],
    this.referenceAnswer,
    this.explanation = '',
  });

  final String question;
  final QuizQuestionType questionType;
  final String? codeSnippet;
  final String? imageUrl;
  final List<String> options;
  final int? correctOptionIndex;
  final List<int> correctOptionIndices;
  final String? correctText;
  final List<MatchingPairEntity> pairs;
  final String? referenceAnswer;
  final String explanation;

  String get effectiveReferenceAnswer {
    final ref = (referenceAnswer ?? '').trim();
    if (ref.isNotEmpty) return ref;
    return (correctText ?? '').trim();
  }

  /// Evaluates user answer across all quiz & task formats supported by FastAPI v11.
  bool evaluateAnswer({
    int? selectedOptionIndex,
    List<int> selectedOptionIndices = const [],
    String typedText = '',
    Map<int, int> matchedPairIndices = const {},
    bool? selfCheckPassed,
  }) {
    switch (questionType) {
      case QuizQuestionType.singleChoice:
      case QuizQuestionType.trueFalse:
        return selectedOptionIndex != null &&
            selectedOptionIndex == correctOptionIndex;
      case QuizQuestionType.multipleChoice:
        if (correctOptionIndices.isEmpty) return false;
        final expected = correctOptionIndices.toSet();
        final actual = selectedOptionIndices.toSet();
        return expected.length == actual.length && expected.containsAll(actual);
      case QuizQuestionType.textInput:
        final expected = (correctText ?? '').trim().toLowerCase();
        return expected.isNotEmpty && typedText.trim().toLowerCase() == expected;
      case QuizQuestionType.matching:
        if (pairs.isEmpty || matchedPairIndices.length != pairs.length) {
          return false;
        }
        for (var i = 0; i < pairs.length; i++) {
          final r = matchedPairIndices[i];
          if (r == null || r < 0 || r >= pairs.length) return false;
          if (pairs[i].right.trim() != pairs[r].right.trim()) return false;
        }
        return true;
      case QuizQuestionType.selfCheck:
        return selfCheckPassed == true;
    }
  }

  String readableCorrectAnswer() {
    switch (questionType) {
      case QuizQuestionType.singleChoice:
      case QuizQuestionType.trueFalse:
        final idx = correctOptionIndex;
        if (idx != null && idx >= 0 && idx < options.length) {
          return options[idx];
        }
        return '';
      case QuizQuestionType.multipleChoice:
        return correctOptionIndices
            .where((i) => i >= 0 && i < options.length)
            .map((i) => options[i])
            .join(', ');
      case QuizQuestionType.textInput:
        return correctText ?? '';
      case QuizQuestionType.matching:
        return pairs.map((p) => '${p.left} — ${p.right}').join('; ');
      case QuizQuestionType.selfCheck:
        return effectiveReferenceAnswer;
    }
  }

  @override
  List<Object?> get props => [
        question,
        questionType,
        codeSnippet,
        imageUrl,
        options,
        correctOptionIndex,
        correctOptionIndices,
        correctText,
        pairs,
        referenceAnswer,
        explanation,
      ];
}

/// v9 Stepik x Quizlet bridge: key terms embedded inside a 5-minute lesson.
class LessonKeyTermEntity extends Equatable {
  const LessonKeyTermEntity({
    required this.term,
    required this.definition,
  });

  final String term;
  final String definition;

  @override
  List<Object?> get props => [term, definition];
}

class LessonSummaryEntity extends Equatable {
  const LessonSummaryEntity({
    required this.id,
    this.moduleId,
    required this.orderIndex,
    required this.title,
    this.lessonType = 'theory',
    required this.estimatedMinutes,
    required this.rewardCoins,
    required this.quizzesCount,
    this.keyTermsCount = 0,
    this.hasVideo = false,
    this.isCompleted = false,
  });

  final String id;
  final String? moduleId;
  final int orderIndex;
  final String title;
  final String lessonType; // 'theory' | 'practice' | 'quiz'
  final int estimatedMinutes;
  final int rewardCoins;
  final int quizzesCount;
  final int keyTermsCount;
  final bool hasVideo;
  final bool isCompleted;

  LessonSummaryEntity copyWith({bool? isCompleted, bool? hasVideo}) {
    return LessonSummaryEntity(
      id: id,
      moduleId: moduleId,
      orderIndex: orderIndex,
      title: title,
      lessonType: lessonType,
      estimatedMinutes: estimatedMinutes,
      rewardCoins: rewardCoins,
      quizzesCount: quizzesCount,
      keyTermsCount: keyTermsCount,
      hasVideo: hasVideo ?? this.hasVideo,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => [
        id,
        moduleId,
        orderIndex,
        title,
        lessonType,
        estimatedMinutes,
        rewardCoins,
        quizzesCount,
        keyTermsCount,
        hasVideo,
        isCompleted,
      ];
}

class LessonEntity extends Equatable {
  const LessonEntity({
    required this.id,
    required this.courseId,
    this.moduleId,
    required this.orderIndex,
    required this.title,
    this.lessonType = 'theory',
    required this.estimatedMinutes,
    required this.theoryMarkdown,
    this.videoUrl,
    this.imageUrls = const [],
    this.examples = const [],
    this.quizzes = const [],
    this.keyTerms = const [],
    this.rewardCoins = 10,
    this.isCompleted = false,
    required this.createdAt,
  });

  final String id;
  final String courseId;
  final String? moduleId;
  final int orderIndex;
  final String title;
  final String lessonType; // 'theory' | 'practice' | 'quiz'
  final int estimatedMinutes;
  final String theoryMarkdown;
  final String? videoUrl;
  final List<String> imageUrls;
  final List<LessonExampleEntity> examples;
  final List<QuizQuestionEntity> quizzes;
  final List<LessonKeyTermEntity> keyTerms;
  final int rewardCoins;
  final bool isCompleted;
  final DateTime createdAt;

  bool get hasVideo => videoUrl != null && videoUrl!.trim().isNotEmpty;

  /// Unified key terms derived from both explicit [keyTerms] and all
  /// `QuizQuestionType.matching` task pairs (deduplicated by term).
  List<LessonKeyTermEntity> get effectiveKeyTerms {
    final result = <LessonKeyTermEntity>[];
    final seen = <String>{};
    void addTerm(String rawTerm, String rawDef) {
      final t = rawTerm.trim();
      final d = rawDef.trim();
      if (t.isNotEmpty && d.isNotEmpty && seen.add(t.toLowerCase())) {
        result.add(LessonKeyTermEntity(term: t, definition: d));
      }
    }

    for (final k in keyTerms) {
      addTerm(k.term, k.definition);
    }
    for (final q in quizzes) {
      if (q.questionType == QuizQuestionType.matching) {
        for (final p in q.pairs) {
          addTerm(p.left, p.right);
        }
      }
    }
    return result;
  }

  bool get hasTheoryContent =>
      theoryMarkdown.trim().isNotEmpty ||
      hasVideo ||
      examples.isNotEmpty ||
      imageUrls.isNotEmpty ||
      effectiveKeyTerms.isNotEmpty;

  LessonEntity copyWith({bool? isCompleted, String? videoUrl}) {
    return LessonEntity(
      id: id,
      courseId: courseId,
      moduleId: moduleId,
      orderIndex: orderIndex,
      title: title,
      lessonType: lessonType,
      estimatedMinutes: estimatedMinutes,
      theoryMarkdown: theoryMarkdown,
      videoUrl: videoUrl ?? this.videoUrl,
      imageUrls: imageUrls,
      examples: examples,
      quizzes: quizzes,
      keyTerms: keyTerms,
      rewardCoins: rewardCoins,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        courseId,
        moduleId,
        orderIndex,
        title,
        lessonType,
        estimatedMinutes,
        theoryMarkdown,
        videoUrl,
        imageUrls,
        examples,
        quizzes,
        keyTerms,
        rewardCoins,
        isCompleted,
        createdAt,
      ];
}

class LessonMistakeInputEntity extends Equatable {
  const LessonMistakeInputEntity({
    required this.prompt,
    required this.correctAnswer,
    this.userAnswer = '',
    this.options = const [],
    this.explanation = '',
  });

  final String prompt;
  final String correctAnswer;
  final String userAnswer;
  final List<String> options;
  final String explanation;

  @override
  List<Object?> get props => [
        prompt,
        correctAnswer,
        userAnswer,
        options,
        explanation,
      ];
}

class LessonCompletionResultEntity extends Equatable {
  const LessonCompletionResultEntity({
    required this.lessonId,
    required this.courseId,
    required this.firstTimeCompleted,
    required this.xpAwarded,
    required this.newXpTotal,
    required this.level,
    required this.leveledUp,
    required this.rankCode,
    required this.rankTitle,
    required this.coinsAwarded,
    required this.streakBonusAwarded,
    required this.newCoinsBalance,
    required this.currentStreak,
    required this.courseProgressPercent,
    required this.courseCompleted,
    this.accuracyPercent = 100.0,
    this.streakUpdatedToday = false,
    this.unlockedAchievementTitles = const [],
    this.mistakesRecorded = 0,
    this.availableKeyTermsCount = 0,
    this.queuedOffline = false,
  });

  final String lessonId;
  final String courseId;
  final bool firstTimeCompleted;
  final int xpAwarded;
  final int newXpTotal;
  final int level;
  final bool leveledUp;
  final String rankCode;
  final String rankTitle;
  final int coinsAwarded;
  final int streakBonusAwarded;
  final int newCoinsBalance;
  final int currentStreak;
  final double courseProgressPercent;
  final bool courseCompleted;
  final double accuracyPercent;
  final bool streakUpdatedToday;
  final List<String> unlockedAchievementTitles;
  final int mistakesRecorded;
  final int availableKeyTermsCount;
  final bool queuedOffline;

  @override
  List<Object?> get props => [
        lessonId,
        courseId,
        firstTimeCompleted,
        xpAwarded,
        newXpTotal,
        level,
        leveledUp,
        rankCode,
        rankTitle,
        coinsAwarded,
        streakBonusAwarded,
        newCoinsBalance,
        currentStreak,
        courseProgressPercent,
        courseCompleted,
        accuracyPercent,
        streakUpdatedToday,
        unlockedAchievementTitles,
        mistakesRecorded,
        availableKeyTermsCount,
        queuedOffline,
      ];
}

class ExportedTermsModuleEntity extends Equatable {
  const ExportedTermsModuleEntity({
    required this.id,
    required this.title,
    this.folderId,
    required this.termsCount,
    required this.isPublic,
  });

  final String id;
  final String title;
  final String? folderId;
  final int termsCount;
  final bool isPublic;

  @override
  List<Object?> get props => [id, title, folderId, termsCount, isPublic];
}

class LessonDraftInput extends Equatable {
  const LessonDraftInput({
    this.id,
    required this.title,
    this.orderIndex,
    this.lessonType = 'theory',
    this.estimatedMinutes = 5,
    required this.theoryMarkdown,
    this.videoUrl,
    this.imageUrls = const [],
    this.examples = const [],
    this.quizzes = const [],
    this.keyTerms = const [],
    this.rewardCoins = 10,
  });

  /// Server id of an already persisted lesson (null for brand-new drafts).
  final String? id;
  final String title;
  final int? orderIndex;
  final String lessonType; // 'theory' | 'practice' | 'quiz'
  final int estimatedMinutes;
  final String theoryMarkdown;
  final String? videoUrl;
  final List<String> imageUrls;
  final List<LessonExampleEntity> examples;
  final List<QuizQuestionEntity> quizzes;
  final List<LessonKeyTermEntity> keyTerms;
  final int rewardCoins;

  bool get hasVideo => videoUrl != null && videoUrl!.trim().isNotEmpty;

  factory LessonDraftInput.fromLesson(LessonEntity lesson) {
    return LessonDraftInput(
      id: lesson.id,
      title: lesson.title,
      orderIndex: lesson.orderIndex,
      lessonType: lesson.lessonType,
      estimatedMinutes: lesson.estimatedMinutes,
      theoryMarkdown: lesson.theoryMarkdown,
      videoUrl: lesson.videoUrl,
      imageUrls: lesson.imageUrls,
      examples: lesson.examples,
      quizzes: lesson.quizzes,
      keyTerms: lesson.keyTerms,
      rewardCoins: lesson.rewardCoins,
    );
  }

  LessonDraftInput copyWith({
    String? title,
    int? orderIndex,
    String? lessonType,
    int? estimatedMinutes,
    String? theoryMarkdown,
    String? videoUrl,
    bool clearVideoUrl = false,
    List<String>? imageUrls,
    List<LessonExampleEntity>? examples,
    List<QuizQuestionEntity>? quizzes,
    List<LessonKeyTermEntity>? keyTerms,
    int? rewardCoins,
  }) {
    return LessonDraftInput(
      id: id,
      title: title ?? this.title,
      orderIndex: orderIndex ?? this.orderIndex,
      lessonType: lessonType ?? this.lessonType,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      theoryMarkdown: theoryMarkdown ?? this.theoryMarkdown,
      videoUrl: clearVideoUrl ? null : (videoUrl ?? this.videoUrl),
      imageUrls: imageUrls ?? this.imageUrls,
      examples: examples ?? this.examples,
      quizzes: quizzes ?? this.quizzes,
      keyTerms: keyTerms ?? this.keyTerms,
      rewardCoins: rewardCoins ?? this.rewardCoins,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        orderIndex,
        lessonType,
        estimatedMinutes,
        theoryMarkdown,
        videoUrl,
        imageUrls,
        examples,
        quizzes,
        keyTerms,
        rewardCoins,
      ];
}