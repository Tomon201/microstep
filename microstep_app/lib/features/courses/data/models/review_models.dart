import '../../domain/entities/review_entities.dart';

class CourseReviewModel extends CourseReviewEntity {
  const CourseReviewModel({
    required super.id,
    required super.userId,
    required super.userName,
    super.avatarUrl,
    required super.rating,
    required super.comment,
    required super.createdAt,
  });

  factory CourseReviewModel.fromJson(Map<String, dynamic> json) {
    return CourseReviewModel(
      id: json['id'] as String,
      userId: (json['user_id'] as String?) ?? '',
      userName: (json['user_name'] as String?) ?? 'Пользователь',
      avatarUrl: json['avatar_url'] as String?,
      rating: (json['rating'] as num?)?.toInt() ?? 5,
      comment: (json['comment'] as String?) ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now().toUtc(),
    );
  }
}

class CourseReviewsListModel extends CourseReviewsListEntity {
  const CourseReviewsListModel({
    required super.averageRating,
    required super.reviewsCount,
    super.items,
  });

  factory CourseReviewsListModel.fromJson(Map<String, dynamic> json) {
    return CourseReviewsListModel(
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: (json['reviews_count'] as num?)?.toInt() ?? 0,
      items: (json['items'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map(
            (item) =>
                CourseReviewModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
    );
  }
}

class ReviewMutationResultModel extends ReviewMutationResultEntity {
  const ReviewMutationResultModel({
    required super.id,
    required super.averageRating,
    required super.reviewsCount,
  });

  factory ReviewMutationResultModel.fromJson(Map<String, dynamic> json) {
    return ReviewMutationResultModel(
      id: (json['id'] as String?) ?? '',
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: (json['reviews_count'] as num?)?.toInt() ?? 0,
    );
  }
}
