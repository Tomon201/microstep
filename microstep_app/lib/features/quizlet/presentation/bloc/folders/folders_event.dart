import 'package:equatable/equatable.dart';

sealed class FoldersEvent extends Equatable {
  const FoldersEvent();

  @override
  List<Object?> get props => const [];
}

final class FoldersRequested extends FoldersEvent {
  const FoldersRequested({this.tab = 'my', this.query});

  final String tab; // 'my' | 'public'
  final String? query;

  @override
  List<Object?> get props => [tab, query];
}

final class FolderDetailRequested extends FoldersEvent {
  const FolderDetailRequested(this.folderId);
  final String folderId;

  @override
  List<Object?> get props => [folderId];
}

final class FolderCreated extends FoldersEvent {
  const FolderCreated({
    required this.title,
    this.description = '',
    this.isPublic = true,
  });

  final String title;
  final String description;
  final bool isPublic;

  @override
  List<Object?> get props => [title, description, isPublic];
}

final class FolderDeleted extends FoldersEvent {
  const FolderDeleted(this.folderId);
  final String folderId;

  @override
  List<Object?> get props => [folderId];
}

final class FolderSaveToggled extends FoldersEvent {
  const FolderSaveToggled({required this.folderId, required this.save});

  final String folderId;
  final bool save;

  @override
  List<Object?> get props => [folderId, save];
}

final class StandaloneModuleCreated extends FoldersEvent {
  const StandaloneModuleCreated({
    required this.title,
    this.description = '',
    this.folderId,
    this.isPublic = true,
  });

  final String title;
  final String description;
  final String? folderId;
  final bool isPublic;

  @override
  List<Object?> get props => [title, description, folderId, isPublic];
}
