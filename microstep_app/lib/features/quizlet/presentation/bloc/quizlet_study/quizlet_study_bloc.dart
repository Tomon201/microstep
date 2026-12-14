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
    on<StudyCardFavoriteToggled>(_onFavoriteToggled);
    on<StudyCardDirectionToggled>(_onDirectionToggled);
    on<FlashcardFlipped>(_onFlashcardFlipped);
    on<FlashcardGraded>(_onFlashcardGraded);
    on<LearnAnswerSubmitted>(_onLearnAnswerSubmitted);
    on<LearnNextCardPressed>(_onLearnNextCardPressed);
    on<LearnOverrideCorrectPressed>(_onLearnOverrideCorrectPressed);
    on<LearnInputModeToggled>(_onLearnInputModeToggled);
    on<MatchTileSelected>(_onMatchTileSelected);
    on<TestAnswerSelected>(_onTestAnswerSelected);
    on<TestSubmitted>(_onTestSubmitted);
    on<QuizletRepeatHardTermsRequested>(_onRepeatHardTerms);
    on<QuizletRestartSessionRequested>(_onRestartSession);
  }

  final QuizletRepository _repository;
  final Random _random = Random();
  DateTime _sessionStartedAt = DateTime.now();
  List<FlashcardTermEntity> _fullPoolForDistractors = const [];
  QuizletStudyStarted? _lastStartEvent;

  Future<void> _onStarted(
    QuizletStudyStarted event,
    Emitter<QuizletStudyState> emit,
  ) async {
    _lastStartEvent = event;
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
        testQuestions: event.mode == QuizletStudyMode.test
            ? _buildTestQuestions(activeDeck, event.showTermFirst)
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
        .where((s) => s.trim().toLowerCase() != correct.trim().toLowerCase())
        .toSet()
        .toList()
      ..shuffle(_random);

    return <String>[correct, ...distractors.take(3)]..shuffle(_random);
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

  List<QuizletTestQuestion> _buildTestQuestions(
    List<FlashcardTermEntity> deck,
    bool showTermFirst,
  ) {
    final questions = <QuizletTestQuestion>[];
    final hasDistractors = _fullPoolForDistractors.length >= 2;

    for (var i = 0; i < deck.length; i++) {
      final card = deck[i];
      final prompt = showTermFirst ? card.term : card.definition;
      final answer = showTermFirst ? card.definition : card.term;

      if (!hasDistractors || i % 3 == 2) {
        questions.add(
          QuizletTestQuestion(
            term: card,
            type: QuizletTestQuestionType.written,
            prompt: prompt,
            expectedAnswer: answer,
          ),
        );
      } else if (i % 3 == 1) {
        final otherChoices = _fullPoolForDistractors
            .where((t) => t.id != card.id)
            .map((t) => showTermFirst ? t.definition : t.term)
            .where((s) => s.trim().toLowerCase() != answer.trim().toLowerCase())
            .toList();
        final makeTrue = otherChoices.isEmpty || _random.nextBool();
        final candidate = makeTrue
            ? answer
            : otherChoices[_random.nextInt(otherChoices.length)];
        questions.add(
          QuizletTestQuestion(
            term: card,
            type: QuizletTestQuestionType.trueFalse,
            prompt: prompt,
            expectedAnswer: makeTrue ? 'true' : 'false',
            candidatePairing: candidate,
            isTruePairing: makeTrue,
          ),
        );
      } else {
        final options = _buildLearnOptions(card, showTermFirst);
        questions.add(
          QuizletTestQuestion(
            term: card,
            type: QuizletTestQuestionType.multipleChoice,
            prompt: prompt,
            expectedAnswer: answer,
            options: options,
          ),
        );
      }
    }
    return questions;
  }

  Future<void> _onFavoriteToggled(
    StudyCardFavoriteToggled event,
    Emitter<QuizletStudyState> emit,
  ) async {
    final current = state;
    if (current is! QuizletStudyActive) return;
    final card = current.currentCard;
    if (card == null) return;

    final res = await _repository.toggleFavoriteTerm(
      moduleId: current.moduleId,
      termId: card.id,
    );
    res.fold(
      onFailure: (_) {},
      onSuccess: (isFav) {
        final updatedDeck = current.deck
            .map((t) => t.id == card.id ? t.copyWith(isFavorite: isFav) : t)
            .toList();
        emit(current.copyWith(deck: updatedDeck));
      },
    );
  }

  void _onDirectionToggled(
    StudyCardDirectionToggled event,
    Emitter<QuizletStudyState> emit,
  ) {
    final current = state;
    if (current is! QuizletStudyActive) return;
    final nextShowTermFirst = !current.showTermFirst;
    emit(
      current.copyWith(
        showTermFirst: nextShowTermFirst,
        isCardFlipped: false,
        learnOptions: current.mode == QuizletStudyMode.learn &&
                current.currentCard != null
            ? _buildLearnOptions(current.currentCard!, nextShowTermFirst)
            : null,
      ),
    );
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
        selectedLearnOption: event.answer,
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

  Future<void> _onLearnOverrideCorrectPressed(
    LearnOverrideCorrectPressed event,
    Emitter<QuizletStudyState> emit,
  ) async {
    final current = state;
    if (current is! QuizletStudyActive ||
        !current.isLearnAnswerChecked ||
        current.isLastLearnCorrect != false ||
        current.isSubmittingSession) {
      return;
    }
    final card = current.currentCard;
    if (card == null) return;

    final mastered = [...current.masteredIds];
    if (!mastered.contains(card.id)) mastered.add(card.id);
    final learning = current.learningIds.where((id) => id != card.id).toList();
    final hard = current.hardIds.where((id) => id != card.id).toList();
    final mistakes = (current.mistakesCount - 1).clamp(0, current.mistakesCount);

    final corrected = current.copyWith(
      masteredIds: mastered,
      learningIds: learning,
      hardIds: hard,
      mistakesCount: mistakes,
      isLastLearnCorrect: true,
    );

    if (corrected.currentIndex >= corrected.deck.length - 1) {
      await _finishSession(emit, corrected);
      return;
    }

    final nextIdx = corrected.currentIndex + 1;
    emit(
      corrected.copyWith(
        currentIndex: nextIdx,
        isLearnAnswerChecked: false,
        clearLearnFeedback: true,
        learnOptions: _buildLearnOptions(
          corrected.deck[nextIdx],
          corrected.showTermFirst,
        ),
      ),
    );
  }

  void _onLearnInputModeToggled(
    LearnInputModeToggled event,
    Emitter<QuizletStudyState> emit,
  ) {
    final current = state;
    if (current is! QuizletStudyActive || current.isLearnAnswerChecked) return;
    emit(current.copyWith(useTypedLearnInput: !current.useTypedLearnInput));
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

  void _onTestAnswerSelected(
    TestAnswerSelected event,
    Emitter<QuizletStudyState> emit,
  ) {
    final current = state;
    if (current is! QuizletStudyActive || current.isSubmittingSession) return;
    if (event.questionIndex < 0 ||
        event.questionIndex >= current.testQuestions.length) {
      return;
    }
    final updated = [...current.testQuestions];
    updated[event.questionIndex] = updated[event.questionIndex].copyWith(
      userAnswer: event.answer,
    );
    emit(current.copyWith(testQuestions: updated));
  }

  Future<void> _onTestSubmitted(
    TestSubmitted event,
    Emitter<QuizletStudyState> emit,
  ) async {
    final current = state;
    if (current is! QuizletStudyActive || !current.canSubmitTest) return;

    final mastered = <String>[];
    final learning = <String>[];
    final hard = <String>[];
    var mistakes = 0;

    for (final q in current.testQuestions) {
      if (q.isCorrect) {
        if (!mastered.contains(q.term.id)) mastered.add(q.term.id);
      } else {
        if (!learning.contains(q.term.id)) learning.add(q.term.id);
        if (!hard.contains(q.term.id)) hard.add(q.term.id);
        mistakes += 1;
      }
    }

    await _finishSession(
      emit,
      current.copyWith(
        masteredIds: mastered,
        learningIds: learning,
        hardIds: hard,
        mistakesCount: mistakes,
      ),
    );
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
          totalCards: completedState.deck.length,
          testQuestions: completedState.testQuestions,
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

  void _onRestartSession(
    QuizletRestartSessionRequested event,
    Emitter<QuizletStudyState> emit,
  ) {
    final last = _lastStartEvent;
    if (last == null) return;
    add(last);
  }
}
