import 'package:equatable/equatable.dart';

import '../../../domain/entities/course_entities.dart';

enum CourseEditorStatus { loading, loadError, editing, saving, saved }

enum CourseEditorError { none, titleTooShort, noLessons, load, save }

final class CourseEditorState extends Equatable {
  const CourseEditorState({
    this.courseId,
    this.original,
    this.title = '',
    this.description = '',
    this.coverUrl,
    this.category = 'General',
    this.tags = const [],
    this.difficulty = 'beginner',
    this.isPublic = true,
    this.isDraft = true,
    this.priceCoins = 0,
    this.modules = const [],
    this.status = CourseEditorStatus.editing,
    this.isDirty = false,
    this.savedCourse,
    this.savedAsDraft = false,
    this.error = CourseEditorError.none,
    this.errorMessage,
  });

  /// Null while creating a brand-new course.
  final String? courseId;
  final CourseEditSnapshot? original;
  final String title;
  final String description;
  final String? coverUrl;
  final String category;
  final List<String> tags;
  final String difficulty;
  final bool isPublic;

  /// Whether the persisted course is currently a draft (always true for new).
  final bool isDraft;
  final int priceCoins;
  final List<CourseModuleDraft> modules;
  final CourseEditorStatus status;
  final bool isDirty;
  final CourseDetailEntity? savedCourse;
  final bool savedAsDraft;
  final CourseEditorError error;
  final String? errorMessage;

  bool get isEditingExisting => courseId != null;
  bool get isSaving => status == CourseEditorStatus.saving;

  int get lessonsCount =>
      modules.fold<int>(0, (acc, m) => acc + m.lessons.length);

  int get totalMinutes =>
      modules.fold<int>(0, (acc, m) => acc + m.totalMinutes);

  CourseEditorState copyWith({
    String? title,
    String? description,
    String? coverUrl,
    bool clearCover = false,
    String? category,
    List<String>? tags,
    String? difficulty,
    bool? isPublic,
    int? priceCoins,
    List<CourseModuleDraft>? modules,
    CourseEditorStatus? status,
    bool? isDirty,
    CourseDetailEntity? savedCourse,
    bool? savedAsDraft,
    CourseEditorError? error,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CourseEditorState(
      courseId: courseId,
      original: original,
      title: title ?? this.title,
      description: description ?? this.description,
      coverUrl: clearCover ? null : (coverUrl ?? this.coverUrl),
      category: category ?? this.category,
      tags: tags ?? this.tags,
      difficulty: difficulty ?? this.difficulty,
      isPublic: isPublic ?? this.isPublic,
      isDraft: isDraft,
      priceCoins: priceCoins ?? this.priceCoins,
      modules: modules ?? this.modules,
      status: status ?? this.status,
      isDirty: isDirty ?? this.isDirty,
      savedCourse: savedCourse ?? this.savedCourse,
      savedAsDraft: savedAsDraft ?? this.savedAsDraft,
      error: clearError ? CourseEditorError.none : (error ?? this.error),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        courseId,
        original,
        title,
        description,
        coverUrl,
        category,
        tags,
        difficulty,
        isPublic,
        isDraft,
        priceCoins,
        modules,
        status,
        isDirty,
        savedCourse,
        savedAsDraft,
        error,
        errorMessage,
      ];
}