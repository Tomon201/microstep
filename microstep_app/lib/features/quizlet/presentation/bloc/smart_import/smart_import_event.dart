import 'dart:typed_data';

import 'package:equatable/equatable.dart';

sealed class SmartImportEvent extends Equatable {
  const SmartImportEvent();

  @override
  List<Object?> get props => const [];
}

/// Live update as user pastes text or edits custom delimiters (e.g. `[niko]`).
final class SmartImportInputChanged extends SmartImportEvent {
  const SmartImportInputChanged({
    this.rawText,
    this.termDelimiter,
    this.cardDelimiter,
    this.replaceExisting,
    this.smartCleanup,
  });

  final String? rawText;
  final String? termDelimiter;
  final String? cardDelimiter;
  final bool? replaceExisting;
  final bool? smartCleanup;

  @override
  List<Object?> get props => [
        rawText,
        termDelimiter,
        cardDelimiter,
        replaceExisting,
        smartCleanup,
      ];
}

final class SmartImportFileSelected extends SmartImportEvent {
  const SmartImportFileSelected({
    required this.fileBytes,
    required this.fileName,
  });

  final Uint8List fileBytes;
  final String fileName;

  @override
  List<Object?> get props => [fileBytes, fileName];
}

final class SmartImportFileCleared extends SmartImportEvent {
  const SmartImportFileCleared();
}

final class SmartImportCommitted extends SmartImportEvent {
  const SmartImportCommitted(this.moduleId);
  final String moduleId;

  @override
  List<Object?> get props => [moduleId];
}

final class SmartImportCreateModuleSubmitted extends SmartImportEvent {
  const SmartImportCreateModuleSubmitted({
    required this.title,
    this.description = '',
    this.folderId,
    this.isPublic = false,
  });

  final String title;
  final String description;
  final String? folderId;
  final bool isPublic;

  @override
  List<Object?> get props => [title, description, folderId, isPublic];
}
