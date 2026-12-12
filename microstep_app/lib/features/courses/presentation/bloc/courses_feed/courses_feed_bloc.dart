import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/course_entities.dart';
import '../../../domain/usecases/courses_usecases.dart';
import 'courses_feed_event.dart';
import 'courses_feed_state.dart';

class CoursesFeedBloc extends Bloc<CoursesFeedEvent, CoursesFeedState> {
  CoursesFeedBloc({required GetCoursesFeedUseCase getCoursesFeed})
      : _getCoursesFeed = getCoursesFeed,
        super(const CoursesFeedLoading()) {
    on<CoursesFeedRequested>(_onRequested);
    on<CoursesFeedRefreshed>(_onRefreshed);
    on<CoursesFeedNextPageRequested>(_onNextPageRequested);
  }

  static const int _pageSize = 20;
  final GetCoursesFeedUseCase _getCoursesFeed;
  CoursesFeedQuery _lastQuery = const CoursesFeedQuery();

  Future<void> _onRequested(
    CoursesFeedRequested event,
    Emitter<CoursesFeedState> emit,
  ) async {
    emit(const CoursesFeedLoading());
    _lastQuery = CoursesFeedQuery(
      query: event.query,
      category: event.category,
      difficulty: event.difficulty,
      sort: event.sort,
      mineOnly: event.mineOnly,
      limit: _pageSize,
      offset: 0,
    );

    final result = await _getCoursesFeed(_lastQuery);
    result.fold(
      onFailure: (failure) => emit(CoursesFeedError(failure.message)),
      onSuccess: (feed) {
        if (feed.items.isEmpty && feed.topCourses.isEmpty) {
          emit(
            CoursesFeedEmpty(
              continueItem: feed.continueItem,
              pendingMistakesCount: feed.pendingMistakesCount,
              activeQuery: event.query,
            ),
          );
        } else {
          emit(
            CoursesFeedLoaded(
              feed: feed,
              query: event.query,
              category: event.category,
              difficulty: event.difficulty,
              sort: event.sort,
              mineOnly: event.mineOnly,
            ),
          );
        }
      },
    );
  }

  Future<void> _onRefreshed(
    CoursesFeedRefreshed event,
    Emitter<CoursesFeedState> emit,
  ) async {
    add(
      CoursesFeedRequested(
        query: _lastQuery.query,
        category: _lastQuery.category,
        difficulty: _lastQuery.difficulty,
        sort: _lastQuery.sort,
        mineOnly: _lastQuery.mineOnly,
      ),
    );
  }

  Future<void> _onNextPageRequested(
    CoursesFeedNextPageRequested event,
    Emitter<CoursesFeedState> emit,
  ) async {
    final current = state;
    if (current is! CoursesFeedLoaded ||
        current.isLoadingMore ||
        !current.hasMore) {
      return;
    }

    emit(current.copyWith(isLoadingMore: true));
    final nextQuery = CoursesFeedQuery(
      query: current.query,
      category: current.category,
      difficulty: current.difficulty,
      sort: current.sort,
      mineOnly: current.mineOnly,
      limit: _pageSize,
      offset: current.feed.items.length,
    );

    final result = await _getCoursesFeed(nextQuery);
    result.fold(
      onFailure: (_) => emit(current.copyWith(isLoadingMore: false)),
      onSuccess: (nextFeed) {
        final mergedFeed = CoursesFeedEntity(
          continueItem: nextFeed.continueItem ?? current.feed.continueItem,
          pendingMistakesCount: nextFeed.pendingMistakesCount,
          topCourses: current.feed.topCourses,
          items: [...current.feed.items, ...nextFeed.items],
          total: nextFeed.total,
          isFromOfflineCache: nextFeed.isFromOfflineCache,
        );
        emit(current.copyWith(feed: mergedFeed, isLoadingMore: false));
      },
    );
  }
}
