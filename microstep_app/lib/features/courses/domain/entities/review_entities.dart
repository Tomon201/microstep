import 'package:equatable/equatable.dart';

class CourseReviewEntity extends Equatable {
  const CourseReviewEntity({
    required this.id,
    required this.userId,
    required this.userName,
    this.avatarUrl,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String userName;
  final String? avatarUrl;
  final int rating; // 1..5
  final String comment;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
        id,
        userId,
        userName,
        avatarUrl,
        rating,
        comment,
        createdAt,
      ];
}

class CourseReviewsListEntity extends Equatable {
  const CourseReviewsListEntity({
    required this.averageRating,
    required this.reviewsCount,
    this.items = const [],
  });

  final double averageRating;
  final int reviewsCount;
  final List<CourseReviewEntity> items;

  @override
  List<Object?> get props => [averageRating, reviewsCount, items];
}

class ReviewMutationResultEntity extends Equatable {
  const ReviewMutationResultEntity({
    required this.id,
    required this.averageRating,
    required this.reviewsCount,
  });

  final String id;
  final double averageRating;
  final int reviewsCount;

  @override
  List<Object?> get props => [id, averageRating, reviewsCount];
}
