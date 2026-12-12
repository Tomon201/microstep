import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../mistakes/domain/repositories/mistakes_repository.dart';
import '../../../domain/entities/course_entities.dart';
import '../../../domain/usecases/courses_usecases.dart';
import 'courses_feed_event.dart';
import 'courses_feed_state.dart';

class CoursesFeedBloc extends Bloc<CoursesFeedEvent, CoursesFeedState> {
  CoursesFeedBloc({
    required GetCoursesFeedUseCase getCoursesFeed,
    ToggleCourseBookmarkUseCase? toggleCourseBookmark,
    MistakesRepository? mistakesRepository,
  })  : _getCoursesFeed = getCoursesFeed,
        _toggleCourseBookmark = toggleCourseBookmark,
        super(const CoursesFeedLoading()) {
    on<CoursesFeedRequested>(_onRequested);
    on<CoursesFeedRefreshed>(_onRefreshed);
    on<CoursesFeedNextPageRequested>(_onNextPageRequested);
    on<CoursesFeedBookmarkToggled>(_onBookmarkToggled);
    on<CoursesFeedPendingMistakesUpdated>(_onPendingMistakesUpdated);

    if (mistakesRepository != null) {
      try {
        _mistakesSub = mistakesRepository.pendingMistakesCountStream.listen(
          (count) => add(CoursesFeedPendingMistakesUpdated(count)),
        );
      } catch (_) {}
    }
  }

  static const int _pageSize = 20;
  final GetCoursesFeedUseCase _getCoursesFeed;
  final ToggleCourseBookmarkUseCase? _toggleCourseBookmark;
  StreamSubscription<int>? _mistakesSub;
  CoursesFeedQuery _lastQuery = const CoursesFeedQuery();

  @override
  Future<void> close() async {
    await _mistakesSub?.cancel();
    return super.close();
  }

  void _onPendingMistakesUpdated(
    CoursesFeedPendingMistakesUpdated event,
    Emitter<CoursesFeedState> emit,
  ) {
    final normalized = event.count < 0 ? 0 : event.count;
    final current = state;
    if (current is CoursesFeedLoaded) {
      emit(
        current.copyWith(
          feed: current.feed.copyWith(pendingMistakesCount: normalized),
        ),
      );
    } else if (current is CoursesFeedEmpty) {
      emit(
        CoursesFeedEmpty(
          continueItem: current.continueItem,
          pendingMistakesCount: normalized,
          activeQuery: current.activeQuery,
          activeCategory: current.activeCategory,
          bookmarked: current.bookmarked,
          mineOnly: current.mineOnly,
        ),
      );
    }
  }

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
      bookmarked: event.bookmarked,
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
              activeCategory: event.category,
              bookmarked: event.bookmarked,
              mineOnly: event.mineOnly,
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
              bookmarked: event.bookmarked,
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
        bookmarked: _lastQuery.bookmarked,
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

    emit(current.copyWith(isLoadingMore: true, clearActionError: true));
    final nextQuery = CoursesFeedQuery(
      query: current.query,
      category: current.category,
      difficulty: current.difficulty,
      sort: current.sort,
      mineOnly: current.mineOnly,
      bookmarked: current.bookmarked,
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

  Future<void> _onBookmarkToggled(
    CoursesFeedBookmarkToggled event,
    Emitter<CoursesFeedState> emit,
  ) async {
    final toggleUseCase = _toggleCourseBookmark;
    final current = state;
    if (toggleUseCase == null || current is! CoursesFeedLoaded) return;

    final previousFeed = current.feed;
    List<CourseCardEntity> patchList(List<CourseCardEntity> list) => list
        .map(
          (c) => c.id == event.courseId
              ? c.copyWith(isBookmarked: event.bookmark)
              : c,
        )
        .toList();

    final updatedTop = patchList(previousFeed.topCourses);
    var updatedItems = patchList(previousFeed.items);
    if (current.bookmarked && !event.bookmark) {
      updatedItems =
          updatedItems.where((c) => c.id != event.courseId).toList();
    }

    final optimisticFeed = CoursesFeedEntity(
      continueItem: previousFeed.continueItem,
      pendingMistakesCount: previousFeed.pendingMistakesCount,
      topCourses: updatedTop,
      items: updatedItems,
      total: (current.bookmarked && !event.bookmark && previousFeed.total > 0)
          ? previousFeed.total - 1
          : previousFeed.total,
      isFromOfflineCache: previousFeed.isFromOfflineCache,
    );

    emit(
      current.copyWith(
        feed: optimisticFeed,
        clearActionError: true,
      ),
    );

    final res = await toggleUseCase(
      ToggleCourseBookmarkParams(
        courseId: event.courseId,
        bookmark: event.bookmark,
      ),
    );

    res.fold(
      onFailure: (failure) => emit(
        current.copyWith(
          feed: previousFeed,
          actionError: failure.message,
        ),
      ),
      onSuccess: (confirmed) {
        if (updatedItems.isEmpty && updatedTop.isEmpty) {
          emit(
            CoursesFeedEmpty(
              continueItem: optimisticFeed.continueItem,
              pendingMistakesCount: optimisticFeed.pendingMistakesCount,
              activeQuery: current.query,
              activeCategory: current.category,
              bookmarked: current.bookmarked,
              mineOnly: current.mineOnly,
            ),
          );
          return;
        }
        final syncedFeed = CoursesFeedEntity(
          continueItem: optimisticFeed.continueItem,
          pendingMistakesCount: optimisticFeed.pendingMistakesCount,
          topCourses: optimisticFeed.topCourses
              .map((c) => c.id == event.courseId
                  ? c.copyWith(isBookmarked: confirmed)
                  : c)
              .toList(),
          items: optimisticFeed.items
              .map((c) => c.id == event.courseId
                  ? c.copyWith(isBookmarked: confirmed)
                  : c)
              .toList(),
          total: optimisticFeed.total,
          isFromOfflineCache: optimisticFeed.isFromOfflineCache,
        );
        emit(
          current.copyWith(
            feed: syncedFeed,
            clearActionError: true,
          ),
        );
      },
    );
  }
}
