import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/course_entities.dart';
import '../../../domain/entities/lesson_entities.dart';
import '../../../domain/usecases/courses_usecases.dart';
import 'course_editor_event.dart';
import 'course_editor_state.dart';

class CourseEditorBloc extends Bloc<CourseEditorEvent, CourseEditorState> {
  CourseEditorBloc({required CreateCourseUseCase createCourse})
      : _createCourse = createCourse,
        super(const CourseEditorState()) {
    on<CourseEditorMetadataUpdated>(_onMetadataUpdated);
    on<CourseEditorLessonAdded>(_onLessonAdded);
    on<CourseEditorLessonUpdated>(_onLessonUpdated);
    on<CourseEditorLessonRemoved>(_onLessonRemoved);
    on<CourseEditorSubmitted>(_onSubmitted);
  }

  final CreateCourseUseCase _createCourse;

  void _onMetadataUpdated(
    CourseEditorMetadataUpdated event,
    Emitter<CourseEditorState> emit,
  ) {
    emit(
      state.copyWith(
        title: event.title,
        description: event.description,
        coverUrl: event.coverUrl,
        category: event.category,
        tags: event.tags,
        difficulty: event.difficulty,
        isPublic: event.isPublic,
        priceCoins: event.priceCoins,
        status: CourseEditorStatus.editing,
        clearError: true,
      ),
    );
  }

  void _onLessonAdded(
    CourseEditorLessonAdded event,
    Emitter<CourseEditorState> emit,
  ) {
    final nextOrder = state.lessons.length + 1;
    final indexed = event.lesson.copyWith(orderIndex: nextOrder);
    emit(
      state.copyWith(
        lessons: [...state.lessons, indexed],
        status: CourseEditorStatus.editing,
      ),
    );
  }

  void _onLessonUpdated(
    CourseEditorLessonUpdated event,
    Emitter<CourseEditorState> emit,
  ) {
    if (event.index < 0 || event.index >= state.lessons.length) return;
    final updated = [...state.lessons];
    updated[event.index] = event.lesson.copyWith(orderIndex: event.index + 1);
    emit(
      state.copyWith(
        lessons: updated,
        status: CourseEditorStatus.editing,
      ),
    );
  }

  void _onLessonRemoved(
    CourseEditorLessonRemoved event,
    Emitter<CourseEditorState> emit,
  ) {
    if (event.index < 0 || event.index >= state.lessons.length) return;
    final updated = <LessonDraftInput>[];
    for (var i = 0; i < state.lessons.length; i++) {
      if (i == event.index) continue;
      updated.add(state.lessons[i].copyWith(orderIndex: updated.length + 1));
    }
    emit(
      state.copyWith(
        lessons: updated,
        status: CourseEditorStatus.editing,
      ),
    );
  }

  Future<void> _onSubmitted(
    CourseEditorSubmitted event,
    Emitter<CourseEditorState> emit,
  ) async {
    if (state.title.trim().length < 2) {
      emit(
        state.copyWith(
          status: CourseEditorStatus.error,
          errorMessage: 'Введите название курса (минимум 2 символа).',
        ),
      );
      return;
    }

    emit(state.copyWith(status: CourseEditorStatus.submitting, clearError: true));
    final draft = CourseDraftInput(
      title: state.title,
      description: state.description,
      coverUrl: state.coverUrl,
      category: state.category,
      tags: state.tags,
      difficulty: state.difficulty,
      isPublic: state.isPublic,
      priceCoins: state.priceCoins,
      lessons: state.lessons,
    );

    final result = await _createCourse(draft);
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          status: CourseEditorStatus.error,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (created) => emit(
        state.copyWith(
          status: CourseEditorStatus.saved,
          savedCourse: created,
          clearError: true,
        ),
      ),
    );
  }
}
