import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/quizlet_entities.dart';
import '../../../domain/repositories/quizlet_repository.dart';
import 'quizlet_study_event.dart';
import 'quizlet_study_state.dart';

class QuizletStudyBloc extends Bloc<QuizletStudyEvent, QuizletStudyState> {
  QuizletStudyBloc({required QuizletRepository repository})
      : _repository = repository,
        super(const QuizletStudyLoading()) {
    on<QuizletStudyStarted>(_onStarted);
    on<FlashcardFlipped>(_onFlashcardFlipped);
    on<FlashcardGraded>(_onFlashcardGraded);
    on<LearnAnswerSubmitted>(_onLearnAnswerSubmitted);
    on<LearnNextCardPressed>(_onLearnNextCardPressed);
    on<MatchTileSelected>(_onMatchTileSelected);
    on<QuizletRepeatHardTermsRequested>(_onRepeatHardTerms);
  }

  final QuizletRepository _repository;
  final Random _random = Random();
  DateTime _sessionStartedAt = DateTime.now();
  List<FlashcardTermEntity> _fullPoolForDistractors = const [];

  Future<void> _onStarted(
    QuizletStudyStarted event,
    Emitter<QuizletStudyState> emit,
  ) async {
    emit(const QuizletStudyLoading());

    List<FlashcardTermEntity> terms;
    if (event.preloadedTerms != null) {
      terms = [...event.preloadedTerms!];
      _fullPoolForDistractors = [...terms];
    } else {
      final res = await _repository.getModuleDetail(
        event.moduleId,
        onlyFavorites: event.onlyFavorites,
        shuffle: event.shuffle,
      );
      if (res.isFailure) {
        emit(QuizletStudyError(res.failureOrNull!.message));
        return;
      }
      terms = [...res.dataOrNull!.terms];
      _fullPoolForDistractors = [...terms];
    }

    if (event.onlyFavorites && event.preloadedTerms != null) {
      terms = terms.where((t) => t.isFavorite).toList();
    }
    if (event.shuffle) {
      terms.shuffle(_random);
    }

    if (terms.isEmpty) {
      emit(QuizletStudyEmpty(onlyFavorites: event.onlyFavorites));
      return;
    }

    _sessionStartedAt = DateTime.now();

    final activeDeck = event.mode == QuizletStudyMode.match
        ? terms.take(6).toList() // Match board uses up to 6 pairs (12 tiles)
        : terms;

    emit(
      QuizletStudyActive(
        moduleId: event.moduleId,
        mode: event.mode,
        deck: activeDeck,
        onlyFavorites: event.onlyFavorites,
        showTermFirst: event.showTermFirst,
        learnOptions: event.mode == QuizletStudyMode.learn
            ? _buildLearnOptions(activeDeck.first, event.showTermFirst)
            : const [],
        matchTiles: event.mode == QuizletStudyMode.match
            ? _buildMatchTiles(activeDeck)
            : const [],
      ),
    );
  }

  List<String> _buildLearnOptions(
    FlashcardTermEntity target,
    bool showTermFirst,
  ) {
    final correct = showTermFirst ? target.definition : target.term;
    final distractors = _fullPoolForDistractors
        .where((t) => t.id != target.id)
        .map((t) => showTermFirst ? t.definition : t.term)
        .toSet()
        .toList()
      ..shuffle(_random);

    final options = <String>[correct, ...distractors.take(3)]..shuffle(_random);
    return options;
  }

  List<MatchBoardTile> _buildMatchTiles(List<FlashcardTermEntity> deck) {
    final tiles = <MatchBoardTile>[];
    for (final card in deck) {
      tiles.add(
        MatchBoardTile(
          tileId: 'term_${card.id}',
          termId: card.id,
          text: card.term,
          isTermSide: true,
        ),
      );
      tiles.add(
        MatchBoardTile(
          tileId: 'def_${card.id}',
          termId: card.id,
          text: card.definition,
          isTermSide: false,
        ),
      );
    }
    tiles.shuffle(_random);
    return tiles;
  }

  void _onFlashcardFlipped(
    FlashcardFlipped event,
    Emitter<QuizletStudyState> emit,
  ) {
    final current = state;
    if (current is! QuizletStudyActive) return;
    emit(current.copyWith(isCardFlipped: !current.isCardFlipped));
  }

  Future<void> _onFlashcardGraded(
    FlashcardGraded event,
    Emitter<QuizletStudyState> emit,
  ) async {
    final current = state;
    if (current is! QuizletStudyActive || current.isSubmittingSession) return;
    final card = current.currentCard;
    if (card == null) return;

    final mastered = [...current.masteredIds];
    final learning = [...current.learningIds];
    final hard = [...current.hardIds];
    var mistakes = current.mistakesCount;

    if (event.knewIt) {
      if (!mastered.contains(card.id)) mastered.add(card.id);
    } else {
      if (!learning.contains(card.id)) learning.add(card.id);
      if (!hard.contains(card.id)) hard.add(card.id);
      mistakes += 1;
    }

    if (current.currentIndex >= current.deck.length - 1) {
      await _finishSession(
        emit,
        current.copyWith(
          masteredIds: mastered,
          learningIds: learning,
          hardIds: hard,
          mistakesCount: mistakes,
        ),
      );
      return;
    }

    emit(
      current.copyWith(
        currentIndex: current.currentIndex + 1,
        isCardFlipped: false,
        masteredIds: mastered,
        learningIds: learning,
        hardIds: hard,
        mistakesCount: mistakes,
      ),
    );
  }

  void _onLearnAnswerSubmitted(
    LearnAnswerSubmitted event,
    Emitter<QuizletStudyState> emit,
  ) {
    final current = state;
    if (current is! QuizletStudyActive || current.isLearnAnswerChecked) return;
    final card = current.currentCard;
    if (card == null) return;

    final expected = current.answerText.trim().toLowerCase();
    final isCorrect = event.answer.trim().toLowerCase() == expected;

    final mastered = [...current.masteredIds];
    final learning = [...current.learningIds];
    final hard = [...current.hardIds];
    var mistakes = current.mistakesCount;

    if (isCorrect) {
      if (!mastered.contains(card.id)) mastered.add(card.id);
    } else {
      if (!learning.contains(card.id)) learning.add(card.id);
      if (!hard.contains(card.id)) hard.add(card.id);
      mistakes += 1;
    }

    emit(
      current.copyWith(
        isLearnAnswerChecked: true,
        isLastLearnCorrect: isCorrect,
        masteredIds: mastered,
        learningIds: learning,
        hardIds: hard,
        mistakesCount: mistakes,
      ),
    );
  }

  Future<void> _onLearnNextCardPressed(
    LearnNextCardPressed event,
    Emitter<QuizletStudyState> emit,
  ) async {
    final current = state;
    if (current is! QuizletStudyActive || current.isSubmittingSession) return;

    if (current.currentIndex >= current.deck.length - 1) {
      await _finishSession(emit, current);
      return;
    }

    final nextIdx = current.currentIndex + 1;
    emit(
      current.copyWith(
        currentIndex: nextIdx,
        isLearnAnswerChecked: false,
        clearLearnFeedback: true,
        learnOptions: _buildLearnOptions(
          current.deck[nextIdx],
          current.showTermFirst,
        ),
      ),
    );
  }

  Future<void> _onMatchTileSelected(
    MatchTileSelected event,
    Emitter<QuizletStudyState> emit,
  ) async {
    final current = state;
    if (current is! QuizletStudyActive || current.isSubmittingSession) return;

    final tapped = current.matchTiles
        .where((t) => t.tileId == event.tileId && !t.isMatched)
        .firstOrNull;
    if (tapped == null) return;

    if (current.selectedMatchTileId == null) {
      emit(
        current.copyWith(
          selectedMatchTileId: tapped.tileId,
          mismatchedTileIds: const [],
        ),
      );
      return;
    }

    if (current.selectedMatchTileId == tapped.tileId) {
      emit(current.copyWith(clearSelectedTile: true));
      return;
    }

    final first = current.matchTiles
        .where((t) => t.tileId == current.selectedMatchTileId)
        .firstOrNull;
    if (first == null) {
      emit(current.copyWith(selectedMatchTileId: tapped.tileId));
      return;
    }

    final isMatch =
        first.termId == tapped.termId && first.isTermSide != tapped.isTermSide;
    if (isMatch) {
      final updatedTiles = current.matchTiles
          .map(
            (t) => (t.tileId == first.tileId || t.tileId == tapped.tileId)
                ? t.copyWith(isMatched: true)
                : t,
          )
          .toList();
      final mastered = current.hardIds.contains(tapped.termId)
          ? current.masteredIds
          : [...current.masteredIds, tapped.termId];

      final nextState = current.copyWith(
        matchTiles: updatedTiles,
        clearSelectedTile: true,
        mismatchedTileIds: const [],
        masteredIds: mastered,
      );

      final allMatched = updatedTiles.every((t) => t.isMatched);
      if (allMatched) {
        await _finishSession(emit, nextState);
      } else {
        emit(nextState);
      }
    } else {
      final hard = {...current.hardIds, first.termId, tapped.termId}.toList();
      final learning = {
        ...current.learningIds,
        first.termId,
        tapped.termId,
      }.toList();
      emit(
        current.copyWith(
          clearSelectedTile: true,
          mismatchedTileIds: [first.tileId, tapped.tileId],
          hardIds: hard,
          learningIds: learning,
          mistakesCount: current.mistakesCount + 1,
        ),
      );
    }
  }

  Future<void> _finishSession(
    Emitter<QuizletStudyState> emit,
    QuizletStudyActive completedState,
  ) async {
    emit(completedState.copyWith(isSubmittingSession: true));
    final duration = DateTime.now()
        .difference(_sessionStartedAt)
        .inSeconds
        .clamp(1, 7200);

    final masteredUnique = completedState.masteredIds.toSet().toList();
    final hardUnique = completedState.hardIds.toSet().toList();
    final learningUnique = completedState.learningIds
        .toSet()
        .difference(masteredUnique.toSet())
        .toList();

    final res = await _repository.submitStudySession(
      QuizletSessionSubmitParams(
        moduleId: completedState.moduleId,
        mode: completedState.mode,
        onlyFavorites: completedState.onlyFavorites,
        totalCards: completedState.deck.length,
        learnedCount: masteredUnique.length,
        mistakesCount: completedState.mistakesCount,
        masteredTermIds: masteredUnique,
        learningTermIds: learningUnique,
        hardTermIds: hardUnique,
        durationSeconds: duration,
      ),
    );

    res.fold(
      onFailure: (failure) => emit(QuizletStudyError(failure.message)),
      onSuccess: (sessionResult) => emit(
        QuizletStudyFinished(
          moduleId: completedState.moduleId,
          mode: completedState.mode,
          onlyFavorites: completedState.onlyFavorites,
          showTermFirst: completedState.showTermFirst,
          result: sessionResult,
        ),
      ),
    );
  }

  void _onRepeatHardTerms(
    QuizletRepeatHardTermsRequested event,
    Emitter<QuizletStudyState> emit,
  ) {
    final current = state;
    if (current is! QuizletStudyFinished || !current.canRepeatHardTerms) return;

    add(
      QuizletStudyStarted(
        moduleId: current.moduleId,
        mode: current.mode,
        onlyFavorites: false,
        showTermFirst: current.showTermFirst,
        shuffle: true,
        preloadedTerms: current.result.hardTerms,
      ),
    );
  }
}
