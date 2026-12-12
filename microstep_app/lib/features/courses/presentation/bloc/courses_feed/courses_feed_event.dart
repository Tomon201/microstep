import 'package:equatable/equatable.dart';

sealed class CoursesFeedEvent extends Equatable {
  const CoursesFeedEvent();

  @override
  List<Object?> get props => const [];
}

final class CoursesFeedRequested extends CoursesFeedEvent {
  const CoursesFeedRequested({
    this.query,
    this.category,
    this.difficulty,
    this.sort = 'newest',
    this.mineOnly = false,
    this.bookmarked = false,
  });

  final String? query;
  final String? category;
  final String? difficulty;
  final String sort; // 'newest' | 'top' | 'free'
  final bool mineOnly;
  final bool bookmarked;

  @override
  List<Object?> get props => [
        query,
        category,
        difficulty,
        sort,
        mineOnly,
        bookmarked,
      ];
}

final class CoursesFeedRefreshed extends CoursesFeedEvent {
  const CoursesFeedRefreshed();
}

final class CoursesFeedNextPageRequested extends CoursesFeedEvent {
  const CoursesFeedNextPageRequested();
}

final class CoursesFeedBookmarkToggled extends CoursesFeedEvent {
  const CoursesFeedBookmarkToggled({
    required this.courseId,
    required this.bookmark,
  });

  final String courseId;
  final bool bookmark;

  @override
  List<Object?> get props => [courseId, bookmark];
}

final class CoursesFeedPendingMistakesUpdated extends CoursesFeedEvent {
  const CoursesFeedPendingMistakesUpdated(this.count);

  final int count;

  @override
  List<Object?> get props => [count];
}
