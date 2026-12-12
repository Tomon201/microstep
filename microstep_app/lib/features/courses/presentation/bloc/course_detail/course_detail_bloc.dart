import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/review_entities.dart';
import '../../../domain/repositories/courses_repository.dart';
import 'course_detail_event.dart';
import 'course_detail_state.dart';

class CourseDetailBloc extends Bloc<CourseDetailEvent, CourseDetailState> {
  CourseDetailBloc({required CoursesRepository repository})
      : _repository = repository,
        super(const CourseDetailLoading()) {
    on<CourseDetailRequested>(_onRequested);
    on<CourseEnrollRequested>(_onEnrollRequested);
    on<CourseOfflineDownloadToggled>(_onOfflineDownloadToggled);
    on<CourseBookmarkToggled>(_onBookmarkToggled);
    on<CourseReviewSubmitted>(_onReviewSubmitted);
    on<CourseMyReviewDeleted>(_onMyReviewDeleted);
  }

  final CoursesRepository _repository;

  Future<void> _onRequested(
    CourseDetailRequested event,
    Emitter<CourseDetailState> emit,
  ) async {
    emit(const CourseDetailLoading());
    final courseFuture = _repository.getCourseDetail(event.courseId);
    final reviewsFuture = _repository.getCourseReviews(event.courseId);

    final courseRes = await courseFuture;
    final reviewsRes = await reviewsFuture;

    courseRes.fold(
      onFailure: (failure) => emit(CourseDetailError(failure.message)),
      onSuccess: (course) {
        final reviews = reviewsRes.dataOrNull ??
            CourseReviewsListEntity(
              averageRating: course.averageRating,
              reviewsCount: course.reviewsCount,
            );
        emit(CourseDetailLoaded(course: course, reviews: reviews));
      },
    );
  }

  Future<void> _onEnrollRequested(
    CourseEnrollRequested event,
    Emitter<CourseDetailState> emit,
  ) async {
    final current = state;
    if (current is! CourseDetailLoaded) return;

    emit(
      current.copyWith(
        isEnrolling: true,
        clearActionError: true,
        clearActionSuccess: true,
      ),
    );
    final res = await _repository.enrollCourse(current.course.id);
    res.fold(
      onFailure: (failure) => emit(
        current.copyWith(
          isEnrolling: false,
          actionError: failure.message,
        ),
      ),
      onSuccess: (card) => emit(
        current.copyWith(
          isEnrolling: false,
          course: current.course.copyWithDetail(
            isEnrolled: true,
            enrolledCount: card.enrolledCount > 0
                ? card.enrolledCount
                : current.course.enrolledCount + 1,
            progressPercent: card.progressPercent,
          ),
          actionSuccess: CourseDetailActionSuccess.enrolled,
        ),
      ),
    );
  }

  Future<void> _onOfflineDownloadToggled(
    CourseOfflineDownloadToggled event,
    Emitter<CourseDetailState> emit,
  ) async {
    final current = state;
    if (current is! CourseDetailLoaded) return;

    emit(
      current.copyWith(
        isDownloadingOffline: true,
        clearActionError: true,
        clearActionSuccess: true,
      ),
    );

    if (current.course.isDownloadedOffline) {
      final res = await _repository.removeOfflineBundle(current.course.id);
      res.fold(
        onFailure: (f) => emit(
          current.copyWith(
            isDownloadingOffline: false,
            actionError: f.message,
          ),
        ),
        onSuccess: (_) => emit(
          current.copyWith(
            isDownloadingOffline: false,
            course: current.course.copyWithDetail(isDownloadedOffline: false),
            actionSuccess: CourseDetailActionSuccess.removedOffline,
          ),
        ),
      );
    } else {
      final res = await _repository.downloadOfflineBundle(current.course.id);
      res.fold(
        onFailure: (f) => emit(
          current.copyWith(
            isDownloadingOffline: false,
            actionError: f.message,
          ),
        ),
        onSuccess: (_) => emit(
          current.copyWith(
            isDownloadingOffline: false,
            course: current.course.copyWithDetail(isDownloadedOffline: true),
            actionSuccess: CourseDetailActionSuccess.downloadedOffline,
          ),
        ),
      );
    }
  }

  Future<void> _onBookmarkToggled(
    CourseBookmarkToggled event,
    Emitter<CourseDetailState> emit,
  ) async {
    final current = state;
    if (current is! CourseDetailLoaded || current.isTogglingBookmark) return;

    final previous = current.course.isBookmarked;
    final nextValue = !previous;

    emit(
      current.copyWith(
        isTogglingBookmark: true,
        course: current.course.copyWithDetail(isBookmarked: nextValue),
        clearActionError: true,
        clearActionSuccess: true,
      ),
    );

    final res = await _repository.toggleCourseBookmark(
      courseId: current.course.id,
      bookmark: nextValue,
    );

    res.fold(
      onFailure: (f) => emit(
        current.copyWith(
          isTogglingBookmark: false,
          course: current.course.copyWithDetail(isBookmarked: previous),
          actionError: f.message,
        ),
      ),
      onSuccess: (confirmed) => emit(
        current.copyWith(
          isTogglingBookmark: false,
          course: current.course.copyWithDetail(isBookmarked: confirmed),
          actionSuccess: confirmed
              ? CourseDetailActionSuccess.bookmarked
              : CourseDetailActionSuccess.unbookmarked,
        ),
      ),
    );
  }

  Future<void> _onReviewSubmitted(
    CourseReviewSubmitted event,
    Emitter<CourseDetailState> emit,
  ) async {
    final current = state;
    if (current is! CourseDetailLoaded) return;

    emit(
      current.copyWith(
        isSubmittingReview: true,
        clearActionError: true,
        clearActionSuccess: true,
      ),
    );

    final mutationResult = event.isUpdate
        ? await _repository.updateMyReview(
            courseId: current.course.id,
            rating: event.rating,
            comment: event.comment,
          )
        : await _repository.createReview(
            courseId: current.course.id,
            rating: event.rating,
            comment: event.comment,
          );

    await mutationResult.fold(
      onFailure: (failure) async {
        emit(
          current.copyWith(
            isSubmittingReview: false,
            actionError: failure.message,
          ),
        );
      },
      onSuccess: (summary) async {
        final refreshed = await _repository.getCourseReviews(current.course.id);
        emit(
          current.copyWith(
            isSubmittingReview: false,
            course: current.course.copyWithDetail(
              averageRating: summary.averageRating,
              reviewsCount: summary.reviewsCount,
            ),
            reviews: refreshed.dataOrNull ?? current.reviews,
            actionSuccess: CourseDetailActionSuccess.reviewSubmitted,
          ),
        );
      },
    );
  }

  Future<void> _onMyReviewDeleted(
    CourseMyReviewDeleted event,
    Emitter<CourseDetailState> emit,
  ) async {
    final current = state;
    if (current is! CourseDetailLoaded) return;

    emit(
      current.copyWith(
        isSubmittingReview: true,
        clearActionError: true,
        clearActionSuccess: true,
      ),
    );
    final res = await _repository.deleteMyReview(current.course.id);
    await res.fold(
      onFailure: (failure) async {
        emit(
          current.copyWith(
            isSubmittingReview: false,
            actionError: failure.message,
          ),
        );
      },
      onSuccess: (summary) async {
        final refreshed = await _repository.getCourseReviews(current.course.id);
        emit(
          current.copyWith(
            isSubmittingReview: false,
            course: current.course.copyWithDetail(
              averageRating: summary.averageRating,
              reviewsCount: summary.reviewsCount,
            ),
            reviews: refreshed.dataOrNull ?? current.reviews,
            actionSuccess: CourseDetailActionSuccess.reviewDeleted,
          ),
        );
      },
    );
  }
}
