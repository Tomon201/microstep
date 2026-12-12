import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/repositories/quizlet_repository.dart';
import 'folders_event.dart';
import 'folders_state.dart';

class FoldersBloc extends Bloc<FoldersEvent, FoldersState> {
  FoldersBloc({required QuizletRepository repository})
      : _repository = repository,
        super(const FoldersLoading()) {
    on<FoldersRequested>(_onRequested);
    on<FolderDetailRequested>(_onFolderDetailRequested);
    on<FolderCreated>(_onFolderCreated);
    on<FolderDeleted>(_onFolderDeleted);
    on<FolderSaveToggled>(_onFolderSaveToggled);
    on<StandaloneModuleCreated>(_onModuleCreated);
  }

  final QuizletRepository _repository;
  String _activeTab = 'my';
  String? _activeQuery;

  Future<void> _onRequested(
    FoldersRequested event,
    Emitter<FoldersState> emit,
  ) async {
    emit(const FoldersLoading());
    _activeTab = event.tab;
    _activeQuery = event.query;

    final res = await _repository.getFolders(
      tab: event.tab,
      query: event.query,
    );
    res.fold(
      onFailure: (failure) => emit(FoldersError(failure.message)),
      onSuccess: (folders) {
        if (folders.isEmpty) {
          emit(FoldersEmpty(tab: event.tab, query: event.query));
        } else {
          emit(
            FoldersLoaded(
              folders: folders,
              tab: event.tab,
              query: event.query,
            ),
          );
        }
      },
    );
  }

  Future<void> _onFolderDetailRequested(
    FolderDetailRequested event,
    Emitter<FoldersState> emit,
  ) async {
    final current = state;
    if (current is FoldersLoaded) {
      emit(current.copyWith(isMutating: true, clearActionError: true));
    }
    final res = await _repository.getFolderDetail(event.folderId);
    res.fold(
      onFailure: (failure) {
        if (current is FoldersLoaded) {
          emit(
            current.copyWith(
              isMutating: false,
              actionError: failure.message,
            ),
          );
        } else {
          emit(FoldersError(failure.message));
        }
      },
      onSuccess: (detail) {
        final s = state;
        if (s is FoldersLoaded) {
          emit(
            s.copyWith(
              openedFolderDetail: detail,
              isMutating: false,
              clearActionError: true,
            ),
          );
        } else {
          emit(
            FoldersLoaded(
              folders: [detail],
              tab: _activeTab,
              openedFolderDetail: detail,
            ),
          );
        }
      },
    );
  }

  Future<void> _onFolderCreated(
    FolderCreated event,
    Emitter<FoldersState> emit,
  ) async {
    final current = state;
    if (current is FoldersLoaded) {
      emit(current.copyWith(isMutating: true, clearActionError: true));
    }
    final res = await _repository.createFolder(
      title: event.title,
      description: event.description,
      isPublic: event.isPublic,
    );
    res.fold(
      onFailure: (failure) {
        if (current is FoldersLoaded) {
          emit(
            current.copyWith(
              isMutating: false,
              actionError: failure.message,
            ),
          );
        } else {
          emit(FoldersError(failure.message));
        }
      },
      onSuccess: (created) {
        if (current is FoldersLoaded) {
          emit(
            current.copyWith(
              folders: [created, ...current.folders],
              isMutating: false,
              clearActionError: true,
            ),
          );
        } else {
          emit(FoldersLoaded(folders: [created], tab: _activeTab));
        }
      },
    );
  }

  Future<void> _onFolderDeleted(
    FolderDeleted event,
    Emitter<FoldersState> emit,
  ) async {
    final current = state;
    if (current is! FoldersLoaded) return;

    emit(current.copyWith(isMutating: true, clearActionError: true));
    final res = await _repository.deleteFolder(event.folderId);
    res.fold(
      onFailure: (failure) => emit(
        current.copyWith(isMutating: false, actionError: failure.message),
      ),
      onSuccess: (_) {
        final remaining = current.folders
            .where((f) => f.id != event.folderId)
            .toList();
        if (remaining.isEmpty) {
          emit(FoldersEmpty(tab: current.tab, query: current.query));
        } else {
          emit(current.copyWith(folders: remaining, isMutating: false));
        }
      },
    );
  }

  Future<void> _onFolderSaveToggled(
    FolderSaveToggled event,
    Emitter<FoldersState> emit,
  ) async {
    final current = state;
    if (current is! FoldersLoaded) return;

    final res = await _repository.toggleSaveFolder(
      folderId: event.folderId,
      save: event.save,
    );
    res.fold(
      onFailure: (failure) =>
          emit(current.copyWith(actionError: failure.message)),
      onSuccess: (_) {
        final updated = current.folders
            .map(
              (f) => f.id == event.folderId ? f.copyWith(isSaved: event.save) : f,
            )
            .toList();
        emit(current.copyWith(folders: updated, clearActionError: true));
      },
    );
  }

  Future<void> _onModuleCreated(
    StandaloneModuleCreated event,
    Emitter<FoldersState> emit,
  ) async {
    final current = state;
    if (current is FoldersLoaded) {
      emit(current.copyWith(isMutating: true, clearActionError: true));
    }
    final res = await _repository.createModule(
      title: event.title,
      description: event.description,
      folderId: event.folderId,
      isPublic: event.isPublic,
    );
    res.fold(
      onFailure: (failure) {
        if (current is FoldersLoaded) {
          emit(
            current.copyWith(isMutating: false, actionError: failure.message),
          );
        } else {
          emit(FoldersError(failure.message));
        }
      },
      onSuccess: (module) {
        if (current is FoldersLoaded) {
          emit(
            current.copyWith(
              isMutating: false,
              lastCreatedModule: module,
              clearActionError: true,
            ),
          );
          if (event.folderId != null) {
            add(FolderDetailRequested(event.folderId!));
          }
        } else {
          add(FoldersRequested(tab: _activeTab, query: _activeQuery));
        }
      },
    );
  }
}
