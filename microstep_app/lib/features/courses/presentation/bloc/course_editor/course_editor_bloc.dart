import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/course_entities.dart';
import '../../../domain/usecases/course_builder_usecases.dart';
import 'course_editor_event.dart';
import 'course_editor_state.dart';

/// Drives the course builder (create / edit): metadata, modules, lessons,
/// ordering, and saving as draft or publishing.
class CourseEditorBloc extends Bloc<CourseEditorEvent, CourseEditorState> {
  CourseEditorBloc({
    required LoadCourseForEditUseCase loadCourseForEdit,
    required SaveCourseUseCase saveCourse,
  })  : _loadCourseForEdit = loadCourseForEdit,
        _saveCourse = saveCourse,
        super(const CourseEditorState()) {
    on<CourseEditorStarted>(_onStarted);
    on<CourseEditorMetadataUpdated>(_onMetadataUpdated);
    on<CourseEditorModuleAdded>(_onModuleAdded);
    on<CourseEditorModuleRenamed>(_onModuleRenamed);
    on<CourseEditorModuleRemoved>(_onModuleRemoved);
    on<CourseEditorModuleReordered>(_onModuleReordered);
    on<CourseEditorLessonAdded>(_onLessonAdded);
    on<CourseEditorLessonUpdated>(_onLessonUpdated);
    on<CourseEditorLessonRemoved>(_onLessonRemoved);
    on<CourseEditorLessonReordered>(_onLessonReordered);
    on<CourseEditorLessonMovedToModule>(_onLessonMoved);
    on<CourseEditorSubmitted>(_onSubmitted);
  }

  final LoadCourseForEditUseCase _loadCourseForEdit;
  final SaveCourseUseCase _saveCourse;

  Future<void> _onStarted(
    CourseEditorStarted event,
    Emitter<CourseEditorState> emit,
  ) async {
    final courseId = event.courseId;
    if (courseId == null) {
      emit(const CourseEditorState());
      return;
    }

    emit(
      CourseEditorState(
        courseId: courseId,
        status: CourseEditorStatus.loading,
      ),
    );
    final result = await _loadCourseForEdit(
      LoadCourseForEditParams(
        courseId: courseId,
        fallbackModuleTitle: event.fallbackModuleTitle,
      ),
    );
    result.fold(
      onFailure: (failure) => emit(
        CourseEditorState(
          courseId: courseId,
          status: CourseEditorStatus.loadError,
          error: CourseEditorError.load,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (snapshot) {
        final c = snapshot.course;
        emit(
          _Hydrated.from(courseId: courseId, snapshot: snapshot, course: c),
        );
      },
    );
  }

  CourseEditorState _touch(
    CourseEditorState base, {
    List<CourseModuleDraft>? modules,
  }) {
    return base.copyWith(
      modules: modules,
      status: CourseEditorStatus.editing,
      isDirty: true,
      clearError: true,
    );
  }

  void _onMetadataUpdated(
    CourseEditorMetadataUpdated event,
    Emitter<CourseEditorState> emit,
  ) {
    emit(
      _touch(
        state.copyWith(
          title: event.title,
          description: event.description,
          coverUrl: event.coverUrl,
          clearCover: event.clearCover,
          category: event.category,
          tags: event.tags,
          difficulty: event.difficulty,
          isPublic: event.isPublic,
          priceCoins: event.priceCoins,
        ),
      ),
    );
  }

  void _onModuleAdded(
    CourseEditorModuleAdded event,
    Emitter<CourseEditorState> emit,
  ) {
    emit(
      _touch(
        state,
        modules: [...state.modules, CourseModuleDraft(title: event.title.trim())],
      ),
    );
  }

  void _onModuleRenamed(
    CourseEditorModuleRenamed event,
    Emitter<CourseEditorState> emit,
  ) {
    if (!_validModule(event.index) || event.title.trim().isEmpty) return;
    final modules = [...state.modules];
    modules[event.index] = modules[event.index].copyWith(
      title: event.title.trim(),
    );
    emit(_touch(state, modules: modules));
  }

  void _onModuleRemoved(
    CourseEditorModuleRemoved event,
    Emitter<CourseEditorState> emit,
  ) {
    if (!_validModule(event.index)) return;
    final modules = [...state.modules]..removeAt(event.index);
    emit(_touch(state, modules: modules));
  }

  void _onModuleReordered(
    CourseEditorModuleReordered event,
    Emitter<CourseEditorState> emit,
  ) {
    if (!_validModule(event.oldIndex) ||
        event.newIndex < 0 ||
        event.newIndex >= state.modules.length) {
      return;
    }
    final modules = [...state.modules];
    final item = modules.removeAt(event.oldIndex);
    modules.insert(event.newIndex, item);
    emit(_touch(state, modules: modules));
  }

  void _onLessonAdded(
    CourseEditorLessonAdded event,
    Emitter<CourseEditorState> emit,
  ) {
    if (!_validModule(event.moduleIndex)) return;
    final modules = [...state.modules];
    final module = modules[event.moduleIndex];
    modules[event.moduleIndex] = module.copyWith(
      lessons: [...module.lessons, event.lesson],
    );
    emit(_touch(state, modules: modules));
  }

  void _onLessonUpdated(
    CourseEditorLessonUpdated event,
    Emitter<CourseEditorState> emit,
  ) {
    if (!_validLesson(event.moduleIndex, event.lessonIndex)) return;
    final modules = [...state.modules];
    final lessons = [...modules[event.moduleIndex].lessons];
    lessons[event.lessonIndex] = event.lesson;
    modules[event.moduleIndex] =
        modules[event.moduleIndex].copyWith(lessons: lessons);
    emit(_touch(state, modules: modules));
  }

  void _onLessonRemoved(
    CourseEditorLessonRemoved event,
    Emitter<CourseEditorState> emit,
  ) {
    if (!_validLesson(event.moduleIndex, event.lessonIndex)) return;
    final modules = [...state.modules];
    final lessons = [...modules[event.moduleIndex].lessons]
      ..removeAt(event.lessonIndex);
    modules[event.moduleIndex] =
        modules[event.moduleIndex].copyWith(lessons: lessons);
    emit(_touch(state, modules: modules));
  }

  void _onLessonReordered(
    CourseEditorLessonReordered event,
    Emitter<CourseEditorState> emit,
  ) {
    if (!_validLesson(event.moduleIndex, event.oldIndex)) return;
    final modules = [...state.modules];
    final lessons = [...modules[event.moduleIndex].lessons];
    if (event.newIndex < 0 || event.newIndex >= lessons.length) return;
    final item = lessons.removeAt(event.oldIndex);
    lessons.insert(event.newIndex, item);
    modules[event.moduleIndex] =
        modules[event.moduleIndex].copyWith(lessons: lessons);
    emit(_touch(state, modules: modules));
  }

  void _onLessonMoved(
    CourseEditorLessonMovedToModule event,
    Emitter<CourseEditorState> emit,
  ) {
    if (!_validLesson(event.fromModuleIndex, event.lessonIndex) ||
        !_validModule(event.toModuleIndex) ||
        event.fromModuleIndex == event.toModuleIndex) {
      return;
    }
    final modules = [...state.modules];
    final from = [...modules[event.fromModuleIndex].lessons];
    final lesson = from.removeAt(event.lessonIndex);
    modules[event.fromModuleIndex] =
        modules[event.fromModuleIndex].copyWith(lessons: from);
    modules[event.toModuleIndex] = modules[event.toModuleIndex].copyWith(
      lessons: [...modules[event.toModuleIndex].lessons, lesson],
    );
    emit(_touch(state, modules: modules));
  }

  bool _validModule(int i) => i >= 0 && i < state.modules.length;

  bool _validLesson(int m, int l) =>
      _validModule(m) && l >= 0 && l < state.modules[m].lessons.length;

  Future<void> _onSubmitted(
    CourseEditorSubmitted event,
    Emitter<CourseEditorState> emit,
  ) async {
    if (state.isSaving) return;

    if (state.title.trim().length < 2) {
      emit(
        state.copyWith(
          status: CourseEditorStatus.editing,
          error: CourseEditorError.titleTooShort,
        ),
      );
      return;
    }
    if (!event.asDraft && state.lessonsCount == 0) {
      emit(
        state.copyWith(
          status: CourseEditorStatus.editing,
          error: CourseEditorError.noLessons,
        ),
      );
      return;
    }

    emit(state.copyWith(status: CourseEditorStatus.saving, clearError: true));

    final draft = CourseDraftInput(
      title: state.title.trim(),
      description: state.description.trim(),
      coverUrl: state.coverUrl,
      category: state.category,
      tags: state.tags,
      difficulty: state.difficulty,
      isPublic: state.isPublic,
      isDraft: event.asDraft,
      priceCoins: state.priceCoins,
      modules: _withOrder(state.modules),
    );

    final result = await _saveCourse(
      SaveCourseParams(
        draft: draft,
        courseId: state.courseId,
        original: state.original,
      ),
    );
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          status: CourseEditorStatus.editing,
          error: CourseEditorError.save,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (course) => emit(
        state.copyWith(
          status: CourseEditorStatus.saved,
          savedCourse: course,
          savedAsDraft: event.asDraft,
          isDirty: false,
          clearError: true,
        ),
      ),
    );
  }

  /// Stamps sequential 1-based order indexes across modules.
  List<CourseModuleDraft> _withOrder(List<CourseModuleDraft> modules) {
    var order = 0;
    return [
      for (final m in modules)
        m.copyWith(
          lessons: [
            for (final l in m.lessons) l.copyWith(orderIndex: ++order),
          ],
        ),
    ];
  }
}

extension _Hydrated on CourseEditorState {
  static CourseEditorState from({
    required String courseId,
    required CourseEditSnapshot snapshot,
    required CourseDetailEntity course,
  }) {
    return CourseEditorState(
      courseId: courseId,
      original: snapshot,
      title: course.title,
      description: course.description,
      coverUrl: course.coverUrl,
      category: course.category,
      tags: course.tags,
      difficulty: course.difficulty,
      isPublic: course.isPublic,
      isDraft: course.isDraft,
      priceCoins: course.priceCoins,
      modules: snapshot.modules,
    );
  }
}