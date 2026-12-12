import 'package:equatable/equatable.dart';

import '../../../domain/entities/quizlet_entities.dart';

/// Explicit Loading / Empty / Error / Loaded states for the Folders tab.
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
    this.tab = 'my',
    this.query,
    this.openedFolderDetail,
    this.lastCreatedModule,
    this.isMutating = false,
    this.actionError,
  });

  final List<FolderEntity> folders;
  final String tab;
  final String? query;
  final FolderDetailEntity? openedFolderDetail;
  final ModuleDetailEntity? lastCreatedModule;
  final bool isMutating;
  final String? actionError;

  FoldersLoaded copyWith({
    List<FolderEntity>? folders,
    String? tab,
    String? query,
    FolderDetailEntity? openedFolderDetail,
    ModuleDetailEntity? lastCreatedModule,
    bool? isMutating,
    String? actionError,
    bool clearActionError = false,
  }) {
    return FoldersLoaded(
      folders: folders ?? this.folders,
      tab: tab ?? this.tab,
      query: query ?? this.query,
      openedFolderDetail: openedFolderDetail ?? this.openedFolderDetail,
      lastCreatedModule: lastCreatedModule ?? this.lastCreatedModule,
      isMutating: isMutating ?? this.isMutating,
      actionError:
          clearActionError ? null : (actionError ?? this.actionError),
    );
  }

  @override
  List<Object?> get props => [
        folders,
        tab,
        query,
        openedFolderDetail,
        lastCreatedModule,
        isMutating,
        actionError,
      ];
}
