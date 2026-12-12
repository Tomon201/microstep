import 'package:equatable/equatable.dart';

import '../../../domain/entities/course_entities.dart';

/// Explicit Loading / Empty / Error / Loaded states for the Home Courses Feed.
sealed class CoursesFeedState extends Equatable {
  const CoursesFeedState();

  @override
  List<Object?> get props => const [];
}

final class CoursesFeedLoading extends CoursesFeedState {
  const CoursesFeedLoading();
}

final class CoursesFeedEmpty extends CoursesFeedState {
  const CoursesFeedEmpty({
    this.continueItem,
    this.pendingMistakesCount = 0,
    this.activeQuery,
  });

  final ContinueLearningEntity? continueItem;
  final int pendingMistakesCount;
  final String? activeQuery;

  @override
  List<Object?> get props => [continueItem, pendingMistakesCount, activeQuery];
}

final class CoursesFeedError extends CoursesFeedState {
  const CoursesFeedError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

final class CoursesFeedLoaded extends CoursesFeedState {
  const CoursesFeedLoaded({
    required this.feed,
    this.query,
    this.category,
    this.difficulty,
    this.sort = 'newest',
    this.mineOnly = false,
    this.isLoadingMore = false,
  });

  final CoursesFeedEntity feed;
  final String? query;
  final String? category;
  final String? difficulty;
  final String sort;
  final bool mineOnly;
  final bool isLoadingMore;

  bool get hasMore => feed.items.length < feed.total;

  CoursesFeedLoaded copyWith({
    CoursesFeedEntity? feed,
    bool? isLoadingMore,
  }) {
    return CoursesFeedLoaded(
      feed: feed ?? this.feed,
      query: query,
      category: category,
      difficulty: difficulty,
      sort: sort,
      mineOnly: mineOnly,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [
        feed,
        query,
        category,
        difficulty,
        sort,
        mineOnly,
        isLoadingMore,
      ];
}
