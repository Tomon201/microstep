import 'package:equatable/equatable.dart';

sealed class CourseDetailEvent extends Equatable {
  const CourseDetailEvent();

  @override
  List<Object?> get props => const [];
}

final class CourseDetailRequested extends CourseDetailEvent {
  const CourseDetailRequested(this.courseId);
  final String courseId;

  @override
  List<Object?> get props => [courseId];
}

final class CourseEnrollRequested extends CourseDetailEvent {
  const CourseEnrollRequested();
}

final class CourseOfflineDownloadToggled extends CourseDetailEvent {
  const CourseOfflineDownloadToggled();
}

final class CourseBookmarkToggled extends CourseDetailEvent {
  const CourseBookmarkToggled();
}

final class CourseReviewSubmitted extends CourseDetailEvent {
  const CourseReviewSubmitted({
    required this.rating,
    required this.comment,
    this.isUpdate = false,
  });

  final int rating;
  final String comment;
  final bool isUpdate;

  @override
  List<Object?> get props => [rating, comment, isUpdate];
}

final class CourseMyReviewDeleted extends CourseDetailEvent {
  const CourseMyReviewDeleted();
}
