import 'package:equatable/equatable.dart';

import '../../../domain/entities/quizlet_entities.dart';

sealed class QuizletStudyEvent extends Equatable {
  const QuizletStudyEvent();

  @override
  List<Object?> get props => const [];
}

final class QuizletStudyStarted extends QuizletStudyEvent {
  const QuizletStudyStarted({
    required this.moduleId,
    required this.mode,
    this.onlyFavorites = false,
    this.showTermFirst = true,
    this.shuffle = false,
    this.preloadedTerms,
  });

  final String moduleId;
  final QuizletStudyMode mode; // flashcards | learn | match
  final bool onlyFavorites;
  final bool showTermFirst;
  final bool shuffle;
  final List<FlashcardTermEntity>? preloadedTerms;

  @override
  List<Object?> get props => [
        moduleId,
        mode,
        onlyFavorites,
        showTermFirst,
        shuffle,
        preloadedTerms,
      ];
}

// --- Mode 1: Flashcards (3D flip + Know / Still Learning) ---
final class FlashcardFlipped extends QuizletStudyEvent {
  const FlashcardFlipped();
}

final class FlashcardGraded extends QuizletStudyEvent {
  const FlashcardGraded({required this.knewIt});
  final bool knewIt;

  @override
  List<Object?> get props => [knewIt];
}

// --- Mode 2: Learn (Multiple Choice / Typed input) ---
final class LearnAnswerSubmitted extends QuizletStudyEvent {
  const LearnAnswerSubmitted(this.answer);
  final String answer;

  @override
  List<Object?> get props => [answer];
}

final class LearnNextCardPressed extends QuizletStudyEvent {
  const LearnNextCardPressed();
}

// --- Mode 3: Match (Pair matching board) ---
final class MatchTileSelected extends QuizletStudyEvent {
  const MatchTileSelected(this.tileId);
  final String tileId;

  @override
  List<Object?> get props => [tileId];
}

// --- Results CTA: «Повторить сложные» ---
final class QuizletRepeatHardTermsRequested extends QuizletStudyEvent {
  const QuizletRepeatHardTermsRequested();
}
