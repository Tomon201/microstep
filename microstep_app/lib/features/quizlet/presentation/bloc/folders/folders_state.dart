import 'package:equatable/equatable.dart';

import '../../../domain/entities/quizlet_entities.dart';
import 'folders_event.dart';

/// Explicit Loading / Empty / Error / Loaded states for the Quizlet Hub tab.
sealed class FoldersState extends Equatable {
  const FoldersState();

  @override
  List<Object?> get props => const [];
}

final class FoldersLoading extends FoldersState {
  const FoldersLoading();
}

final class FoldersEmpty extends FoldersState {
  const FoldersEmpty({this.tab = 'my', this.query});

  final String tab;
  final String? query;

  @override
  List<Object?> get props => [tab, query];
}

final class FoldersError extends FoldersState {
  const FoldersError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

final class FoldersLoaded extends FoldersState {
  const FoldersLoaded({
    required this.folders,
    this.modules = const [],
    this.tab = 'my',
    this.query,
    this.contentFilter = QuizletHubFilter.all,
    this.openedFolderDetail,
    this.lastCreatedModule,
    this.isMutating = false,
    this.actionError,
  });

  final List<FolderEntity> folders;
  final List<ModuleSummaryEntity> modules;
  final String tab;
  final String? query;
  final QuizletHubFilter contentFilter;
  final FolderDetailEntity? openedFolderDetail;
  final ModuleDetailEntity? lastCreatedModule;
  final bool isMutating;
  final String? actionError;

  FoldersLoaded copyWith({
    List<FolderEntity>? folders,
    List<ModuleSummaryEntity>? modules,
    String? tab,
    String? query,
    QuizletHubFilter? contentFilter,
    FolderDetailEntity? openedFolderDetail,
    bool clearOpenedFolderDetail = false,
    ModuleDetailEntity? lastCreatedModule,
    bool clearLastCreatedModule = false,
    bool? isMutating,
    String? actionError,
    bool clearActionError = false,
  }) {
    return FoldersLoaded(
      folders: folders ?? this.folders,
      modules: modules ?? this.modules,
      tab: tab ?? this.tab,
      query: query ?? this.query,
      contentFilter: contentFilter ?? this.contentFilter,
      openedFolderDetail: clearOpenedFolderDetail
          ? null
          : (openedFolderDetail ?? this.openedFolderDetail),
      lastCreatedModule: clearLastCreatedModule
          ? null
          : (lastCreatedModule ?? this.lastCreatedModule),
      isMutating: isMutating ?? this.isMutating,
      actionError:
          clearActionError ? null : (actionError ?? this.actionError),
    );
  }

  @override
  List<Object?> get props => [
        folders,
        modules,
        tab,
        query,
        contentFilter,
        openedFolderDetail,
        lastCreatedModule,
        isMutating,
        actionError,
      ];
}
