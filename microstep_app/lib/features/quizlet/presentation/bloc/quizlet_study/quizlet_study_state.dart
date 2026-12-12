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
    this.isLearnAnswerChecked = false,
    this.isLastLearnCorrect,
    this.matchTiles = const [],
    this.selectedMatchTileId,
    this.mismatchedTileIds = const [],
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
  final bool isLearnAnswerChecked;
  final bool? isLastLearnCorrect;

  // Match mode state
  final List<MatchBoardTile> matchTiles;
  final String? selectedMatchTileId;
  final List<String> mismatchedTileIds;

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

  double get progressRatio =>
      deck.isEmpty ? 0.0 : (currentIndex / deck.length).clamp(0.0, 1.0);

  QuizletStudyActive copyWith({
    int? currentIndex,
    bool? isCardFlipped,
    List<String>? learnOptions,
    bool? isLearnAnswerChecked,
    bool? isLastLearnCorrect,
    bool clearLearnFeedback = false,
    List<MatchBoardTile>? matchTiles,
    String? selectedMatchTileId,
    bool clearSelectedTile = false,
    List<String>? mismatchedTileIds,
    List<String>? masteredIds,
    List<String>? learningIds,
    List<String>? hardIds,
    int? mistakesCount,
    bool? isSubmittingSession,
  }) {
    return QuizletStudyActive(
      moduleId: moduleId,
      mode: mode,
      deck: deck,
      onlyFavorites: onlyFavorites,
      showTermFirst: showTermFirst,
      currentIndex: currentIndex ?? this.currentIndex,
      isCardFlipped: isCardFlipped ?? this.isCardFlipped,
      learnOptions: learnOptions ?? this.learnOptions,
      isLearnAnswerChecked: isLearnAnswerChecked ?? this.isLearnAnswerChecked,
      isLastLearnCorrect: clearLearnFeedback
          ? null
          : (isLastLearnCorrect ?? this.isLastLearnCorrect),
      matchTiles: matchTiles ?? this.matchTiles,
      selectedMatchTileId: clearSelectedTile
          ? null
          : (selectedMatchTileId ?? this.selectedMatchTileId),
      mismatchedTileIds: mismatchedTileIds ?? this.mismatchedTileIds,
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
        isLearnAnswerChecked,
        isLastLearnCorrect,
        matchTiles,
        selectedMatchTileId,
        mismatchedTileIds,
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
  });

  final String moduleId;
  final QuizletStudyMode mode;
  final bool onlyFavorites;
  final bool showTermFirst;
  final QuizletSessionResultEntity result;

  bool get canRepeatHardTerms => result.hardTerms.isNotEmpty;

  @override
  List<Object?> get props => [
        moduleId,
        mode,
        onlyFavorites,
        showTermFirst,
        result,
      ];
}
