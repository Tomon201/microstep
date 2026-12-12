import 'package:equatable/equatable.dart';

import '../../../domain/entities/course_entities.dart';
import '../../../domain/entities/review_entities.dart';

enum CourseDetailActionSuccess {
  enrolled,
  downloadedOffline,
  removedOffline,
  bookmarked,
  unbookmarked,
  reviewSubmitted,
  reviewDeleted,
}

sealed class CourseDetailState extends Equatable {
  const CourseDetailState();

  @override
  List<Object?> get props => const [];
}

final class CourseDetailLoading extends CourseDetailState {
  const CourseDetailLoading();
}

final class CourseDetailError extends CourseDetailState {
  const CourseDetailError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

final class CourseDetailLoaded extends CourseDetailState {
  const CourseDetailLoaded({
    required this.course,
    required this.reviews,
    this.isEnrolling = false,
    this.isDownloadingOffline = false,
    this.isTogglingBookmark = false,
    this.isSubmittingReview = false,
    this.actionError,
    this.actionSuccess,
  });

  final CourseDetailEntity course;
  final CourseReviewsListEntity reviews;
  final bool isEnrolling;
  final bool isDownloadingOffline;
  final bool isTogglingBookmark;
  final bool isSubmittingReview;
  final String? actionError;
  final CourseDetailActionSuccess? actionSuccess;

  bool get hasNoLessons => course.lessons.isEmpty;
  bool get hasNoReviews => reviews.items.isEmpty;

  CourseDetailLoaded copyWith({
    CourseDetailEntity? course,
    CourseReviewsListEntity? reviews,
    bool? isEnrolling,
    bool? isDownloadingOffline,
    bool? isTogglingBookmark,
    bool? isSubmittingReview,
    String? actionError,
    bool clearActionError = false,
    CourseDetailActionSuccess? actionSuccess,
    bool clearActionSuccess = false,
  }) {
    return CourseDetailLoaded(
      course: course ?? this.course,
      reviews: reviews ?? this.reviews,
      isEnrolling: isEnrolling ?? this.isEnrolling,
      isDownloadingOffline: isDownloadingOffline ?? this.isDownloadingOffline,
      isTogglingBookmark: isTogglingBookmark ?? this.isTogglingBookmark,
      isSubmittingReview: isSubmittingReview ?? this.isSubmittingReview,
      actionError:
          clearActionError ? null : (actionError ?? this.actionError),
      actionSuccess:
          clearActionSuccess ? null : (actionSuccess ?? this.actionSuccess),
    );
  }

  @override
  List<Object?> get props => [
        course,
        reviews,
        isEnrolling,
        isDownloadingOffline,
        isTogglingBookmark,
        isSubmittingReview,
        actionError,
        actionSuccess,
      ];
}
