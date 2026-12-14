import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/quizlet_entities.dart';
import '../../../domain/repositories/quizlet_repository.dart';
import 'folders_event.dart';
import 'folders_state.dart';

class FoldersBloc extends Bloc<FoldersEvent, FoldersState> {
  FoldersBloc({required QuizletRepository repository})
      : _repository = repository,
        super(const FoldersLoading()) {
    on<FoldersRequested>(_onRequested);
    on<FoldersContentFilterChanged>(_onContentFilterChanged);
    on<FolderDetailRequested>(_onFolderDetailRequested);
    on<FolderOpenedDetailCleared>(_onOpenedDetailCleared);
    on<LastCreatedModuleCleared>(_onLastCreatedModuleCleared);
    on<FolderCreated>(_onFolderCreated);
    on<FolderUpdated>(_onFolderUpdated);
    on<FolderDeleted>(_onFolderDeleted);
    on<FolderSaveToggled>(_onFolderSaveToggled);
    on<StandaloneModuleCreated>(_onModuleCreated);
    on<HubModuleDeleted>(_onHubModuleDeleted);
  }

  final QuizletRepository _repository;
  String _activeTab = 'my';
  String? _activeQuery;
  QuizletHubFilter _activeFilter = QuizletHubFilter.all;

  Future<void> _onRequested(
    FoldersRequested event,
    Emitter<FoldersState> emit,
  ) async {
    emit(const FoldersLoading());
    _activeTab = event.tab;
    _activeQuery = event.query;

    final foldersFuture = _repository.getFolders(
      tab: event.tab,
      query: event.query,
    );
    final modulesFuture = _repository.getModules(
      mineOnly: event.tab == 'my',
      query: event.query,
    );

    final foldersRes = await foldersFuture;
    final modulesRes = await modulesFuture;

    if (foldersRes.isFailure && modulesRes.isFailure) {
      emit(FoldersError(foldersRes.failureOrNull!.message));
      return;
    }

    final folders = foldersRes.dataOrNull ?? const <FolderEntity>[];
    final modules = modulesRes.dataOrNull ?? const <ModuleSummaryEntity>[];

    if (folders.isEmpty && modules.isEmpty) {
      emit(FoldersEmpty(tab: event.tab, query: event.query));
      return;
    }

    emit(
      FoldersLoaded(
        folders: folders,
        modules: modules,
        tab: event.tab,
        query: event.query,
        contentFilter: _activeFilter,
        actionError: foldersRes.failureOrNull?.message ??
            modulesRes.failureOrNull?.message,
      ),
    );
  }

  void _onContentFilterChanged(
    FoldersContentFilterChanged event,
    Emitter<FoldersState> emit,
  ) {
    _activeFilter = event.filter;
    final current = state;
    if (current is FoldersLoaded) {
      emit(current.copyWith(contentFilter: event.filter));
    }
  }

  void _onOpenedDetailCleared(
    FolderOpenedDetailCleared event,
    Emitter<FoldersState> emit,
  ) {
    final current = state;
    if (current is FoldersLoaded && current.openedFolderDetail != null) {
      emit(current.copyWith(clearOpenedFolderDetail: true));
    }
  }

  void _onLastCreatedModuleCleared(
    LastCreatedModuleCleared event,
    Emitter<FoldersState> emit,
  ) {
    final current = state;
    if (current is FoldersLoaded && current.lastCreatedModule != null) {
      emit(current.copyWith(clearLastCreatedModule: true));
    }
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
              contentFilter: _activeFilter,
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
      colorHex: event.colorHex,
      iconName: event.iconName,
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
          emit(
            FoldersLoaded(
              folders: [created],
              tab: _activeTab,
              contentFilter: _activeFilter,
            ),
          );
        }
      },
    );
  }

  Future<void> _onFolderUpdated(
    FolderUpdated event,
    Emitter<FoldersState> emit,
  ) async {
    final current = state;
    if (current is FoldersLoaded) {
      emit(current.copyWith(isMutating: true, clearActionError: true));
    }
    final res = await _repository.updateFolder(
      folderId: event.folderId,
      title: event.title,
      description: event.description,
      colorHex: event.colorHex,
      iconName: event.iconName,
      isPublic: event.isPublic,
    );
    res.fold(
      onFailure: (failure) {
        if (current is FoldersLoaded) {
          emit(
            current.copyWith(isMutating: false, actionError: failure.message),
          );
        }
      },
      onSuccess: (updated) {
        if (current is FoldersLoaded) {
          final updatedFolders = current.folders
              .map((f) => f.id == updated.id ? updated : f)
              .toList();
          emit(
            current.copyWith(
              folders: updatedFolders,
              isMutating: false,
              clearActionError: true,
            ),
          );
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
        final remainingFolders =
            current.folders.where((f) => f.id != event.folderId).toList();
        if (remainingFolders.isEmpty && current.modules.isEmpty) {
          emit(FoldersEmpty(tab: current.tab, query: current.query));
        } else {
          emit(
            current.copyWith(
              folders: remainingFolders,
              isMutating: false,
              clearOpenedFolderDetail:
                  current.openedFolderDetail?.id == event.folderId,
            ),
          );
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
              modules: [module, ...current.modules],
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

  Future<void> _onHubModuleDeleted(
    HubModuleDeleted event,
    Emitter<FoldersState> emit,
  ) async {
    final current = state;
    if (current is! FoldersLoaded) return;

    emit(current.copyWith(isMutating: true, clearActionError: true));
    final res = await _repository.deleteModule(event.moduleId);
    res.fold(
      onFailure: (failure) => emit(
        current.copyWith(isMutating: false, actionError: failure.message),
      ),
      onSuccess: (_) {
        final remainingModules =
            current.modules.where((m) => m.id != event.moduleId).toList();
        if (remainingModules.isEmpty && current.folders.isEmpty) {
          emit(FoldersEmpty(tab: current.tab, query: current.query));
        } else {
          emit(
            current.copyWith(
              modules: remainingModules,
              isMutating: false,
              clearActionError: true,
            ),
          );
        }
      },
    );
  }
}
