import 'package:equatable/equatable.dart';

import '../../../domain/entities/quizlet_entities.dart';

class MatchBoardTile extends Equatable {
  const MatchBoardTile({
    required this.tileId,
    required this.termId,
    required this.text,
    required this.isTermSide,
    this.isMatched = false,
  });

  final String tileId;
  final String termId;
  final String text;
  final bool isTermSide;
  final bool isMatched;

  MatchBoardTile copyWith({bool? isMatched}) {
    return MatchBoardTile(
      tileId: tileId,
      termId: termId,
      text: text,
      isTermSide: isTermSide,
      isMatched: isMatched ?? this.isMatched,
    );
  }

  @override
  List<Object?> get props => [tileId, termId, text, isTermSide, isMatched];
}

enum QuizletTestQuestionType { multipleChoice, trueFalse, written }

class QuizletTestQuestion extends Equatable {
  const QuizletTestQuestion({
    required this.term,
    required this.type,
    required this.prompt,
    required this.expectedAnswer,
    this.candidatePairing,
    this.isTruePairing,
    this.options = const [],
    this.userAnswer,
  });

  final FlashcardTermEntity term;
  final QuizletTestQuestionType type;
  final String prompt;
  final String expectedAnswer;
  final String? candidatePairing;
  final bool? isTruePairing;
  final List<String> options;
  final String? userAnswer;

  bool get isAnswered => userAnswer != null && userAnswer!.trim().isNotEmpty;

  bool get isCorrect {
    if (!isAnswered) return false;
    return userAnswer!.trim().toLowerCase() ==
        expectedAnswer.trim().toLowerCase();
  }

  QuizletTestQuestion copyWith({String? userAnswer}) {
    return QuizletTestQuestion(
      term: term,
      type: type,
      prompt: prompt,
      expectedAnswer: expectedAnswer,
      candidatePairing: candidatePairing,
      isTruePairing: isTruePairing,
      options: options,
      userAnswer: userAnswer ?? this.userAnswer,
    );
  }

  @override
  List<Object?> get props => [
        term,
        type,
        prompt,
        expectedAnswer,
        candidatePairing,
        isTruePairing,
        options,
        userAnswer,
      ];
}

sealed class QuizletStudyState extends Equatable {
  const QuizletStudyState();

  @override
  List<Object?> get props => const [];
}

final class QuizletStudyLoading extends QuizletStudyState {
  const QuizletStudyLoading();
}

final class QuizletStudyEmpty extends QuizletStudyState {
  const QuizletStudyEmpty({this.onlyFavorites = false});
  final bool onlyFavorites;

  @override
  List<Object?> get props => [onlyFavorites];
}

final class QuizletStudyError extends QuizletStudyState {
  const QuizletStudyError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

final class QuizletStudyActive extends QuizletStudyState {
  const QuizletStudyActive({
    required this.moduleId,
    required this.mode,
    required this.deck,
    this.onlyFavorites = false,
    this.showTermFirst = true,
    this.currentIndex = 0,
    this.isCardFlipped = false,
    this.learnOptions = const [],
    this.selectedLearnOption,
    this.useTypedLearnInput = false,
    this.isLearnAnswerChecked = false,
    this.isLastLearnCorrect,
    this.matchTiles = const [],
    this.selectedMatchTileId,
    this.mismatchedTileIds = const [],
    this.testQuestions = const [],
    this.masteredIds = const [],
    this.learningIds = const [],
    this.hardIds = const [],
    this.mistakesCount = 0,
    this.isSubmittingSession = false,
  });

  final String moduleId;
  final QuizletStudyMode mode;
  final List<FlashcardTermEntity> deck;
  final bool onlyFavorites;
  final bool showTermFirst;
  final int currentIndex;
  final bool isCardFlipped;

  // Learn mode state
  final List<String> learnOptions;
  final String? selectedLearnOption;
  final bool useTypedLearnInput;
  final bool isLearnAnswerChecked;
  final bool? isLastLearnCorrect;

  // Match mode state
  final List<MatchBoardTile> matchTiles;
  final String? selectedMatchTileId;
  final List<String> mismatchedTileIds;

  // Test mode state
  final List<QuizletTestQuestion> testQuestions;

  // Grading counters
  final List<String> masteredIds;
  final List<String> learningIds;
  final List<String> hardIds;
  final int mistakesCount;
  final bool isSubmittingSession;

  FlashcardTermEntity? get currentCard =>
      (currentIndex >= 0 && currentIndex < deck.length)
          ? deck[currentIndex]
          : null;

  String get promptText {
    final card = currentCard;
    if (card == null) return '';
    return showTermFirst ? card.term : card.definition;
  }

  String get answerText {
    final card = currentCard;
    if (card == null) return '';
    return showTermFirst ? card.definition : card.term;
  }

  int get matchedPairsCount =>
      matchTiles.where((t) => t.isMatched).length ~/ 2;

  int get totalPairsCount => matchTiles.length ~/ 2;

  int get answeredTestCount =>
      testQuestions.where((q) => q.isAnswered).length;

  bool get canSubmitTest =>
      testQuestions.isNotEmpty &&
      answeredTestCount == testQuestions.length &&
      !isSubmittingSession;

  double get progressRatio {
    if (mode == QuizletStudyMode.match) {
      return totalPairsCount == 0
          ? 0.0
          : (matchedPairsCount / totalPairsCount).clamp(0.0, 1.0);
    }
    if (mode == QuizletStudyMode.test) {
      return testQuestions.isEmpty
          ? 0.0
          : (answeredTestCount / testQuestions.length).clamp(0.0, 1.0);
    }
    return deck.isEmpty ? 0.0 : (currentIndex / deck.length).clamp(0.0, 1.0);
  }

  QuizletStudyActive copyWith({
    List<FlashcardTermEntity>? deck,
    bool? showTermFirst,
    int? currentIndex,
    bool? isCardFlipped,
    List<String>? learnOptions,
    String? selectedLearnOption,
    bool? useTypedLearnInput,
    bool? isLearnAnswerChecked,
    bool? isLastLearnCorrect,
    bool clearLearnFeedback = false,
    List<MatchBoardTile>? matchTiles,
    String? selectedMatchTileId,
    bool clearSelectedTile = false,
    List<String>? mismatchedTileIds,
    List<QuizletTestQuestion>? testQuestions,
    List<String>? masteredIds,
    List<String>? learningIds,
    List<String>? hardIds,
    int? mistakesCount,
    bool? isSubmittingSession,
  }) {
    return QuizletStudyActive(
      moduleId: moduleId,
      mode: mode,
      deck: deck ?? this.deck,
      onlyFavorites: onlyFavorites,
      showTermFirst: showTermFirst ?? this.showTermFirst,
      currentIndex: currentIndex ?? this.currentIndex,
      isCardFlipped: isCardFlipped ?? this.isCardFlipped,
      learnOptions: learnOptions ?? this.learnOptions,
      selectedLearnOption: clearLearnFeedback
          ? null
          : (selectedLearnOption ?? this.selectedLearnOption),
      useTypedLearnInput: useTypedLearnInput ?? this.useTypedLearnInput,
      isLearnAnswerChecked: isLearnAnswerChecked ?? this.isLearnAnswerChecked,
      isLastLearnCorrect: clearLearnFeedback
          ? null
          : (isLastLearnCorrect ?? this.isLastLearnCorrect),
      matchTiles: matchTiles ?? this.matchTiles,
      selectedMatchTileId: clearSelectedTile
          ? null
          : (selectedMatchTileId ?? this.selectedMatchTileId),
      mismatchedTileIds: mismatchedTileIds ?? this.mismatchedTileIds,
      testQuestions: testQuestions ?? this.testQuestions,
      masteredIds: masteredIds ?? this.masteredIds,
      learningIds: learningIds ?? this.learningIds,
      hardIds: hardIds ?? this.hardIds,
      mistakesCount: mistakesCount ?? this.mistakesCount,
      isSubmittingSession: isSubmittingSession ?? this.isSubmittingSession,
    );
  }

  @override
  List<Object?> get props => [
        moduleId,
        mode,
        deck,
        onlyFavorites,
        showTermFirst,
        currentIndex,
        isCardFlipped,
        learnOptions,
        selectedLearnOption,
        useTypedLearnInput,
        isLearnAnswerChecked,
        isLastLearnCorrect,
        matchTiles,
        selectedMatchTileId,
        mismatchedTileIds,
        testQuestions,
        masteredIds,
        learningIds,
        hardIds,
        mistakesCount,
        isSubmittingSession,
      ];
}

final class QuizletStudyFinished extends QuizletStudyState {
  const QuizletStudyFinished({
    required this.moduleId,
    required this.mode,
    required this.onlyFavorites,
    required this.showTermFirst,
    required this.result,
    this.totalCards = 0,
    this.testQuestions = const [],
  });

  final String moduleId;
  final QuizletStudyMode mode;
  final bool onlyFavorites;
  final bool showTermFirst;
  final QuizletSessionResultEntity result;
  final int totalCards;
  final List<QuizletTestQuestion> testQuestions;

  bool get canRepeatHardTerms => result.hardTerms.isNotEmpty;

  int get accuracyPercent {
    final denom = totalCards > 0
        ? totalCards
        : (result.learnedCount + result.mistakesCount);
    if (denom <= 0) return 100;
    return ((result.learnedCount / denom) * 100).round().clamp(0, 100);
  }

  @override
  List<Object?> get props => [
        moduleId,
        mode,
        onlyFavorites,
        showTermFirst,
        result,
        totalCards,
        testQuestions,
      ];
}
