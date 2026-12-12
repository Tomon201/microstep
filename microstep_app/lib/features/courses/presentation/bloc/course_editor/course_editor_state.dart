import 'package:equatable/equatable.dart';

import '../../../domain/entities/course_entities.dart';
import '../../../domain/entities/lesson_entities.dart';

enum CourseEditorStatus { editing, submitting, saved, error }

final class CourseEditorState extends Equatable {
  const CourseEditorState({
    this.title = '',
    this.description = '',
    this.coverUrl,
    this.category = 'General',
    this.tags = const [],
    this.difficulty = 'beginner',
    this.isPublic = true,
    this.priceCoins = 0,
    this.lessons = const [],
    this.status = CourseEditorStatus.editing,
    this.savedCourse,
    this.errorMessage,
  });

  final String title;
  final String description;
  final String? coverUrl;
  final String category;
  final List<String> tags;
  final String difficulty;
  final bool isPublic;
  final int priceCoins;
  final List<LessonDraftInput> lessons;
  final CourseEditorStatus status;
  final CourseDetailEntity? savedCourse;
  final String? errorMessage;

  bool get canSubmit =>
      title.trim().length >= 2 && status != CourseEditorStatus.submitting;

  CourseEditorState copyWith({
    String? title,
    String? description,
    String? coverUrl,
    String? category,
    List<String>? tags,
    String? difficulty,
    bool? isPublic,
    int? priceCoins,
    List<LessonDraftInput>? lessons,
    CourseEditorStatus? status,
    CourseDetailEntity? savedCourse,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CourseEditorState(
      title: title ?? this.title,
      description: description ?? this.description,
      coverUrl: coverUrl ?? this.coverUrl,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      difficulty: difficulty ?? this.difficulty,
      isPublic: isPublic ?? this.isPublic,
      priceCoins: priceCoins ?? this.priceCoins,
      lessons: lessons ?? this.lessons,
      status: status ?? this.status,
      savedCourse: savedCourse ?? this.savedCourse,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        title,
        description,
        coverUrl,
        category,
        tags,
        difficulty,
        isPublic,
        priceCoins,
        lessons,
        status,
        savedCourse,
        errorMessage,
      ];
}
