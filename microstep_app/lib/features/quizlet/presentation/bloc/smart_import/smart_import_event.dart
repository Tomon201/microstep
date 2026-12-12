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
  });

  final String? rawText;
  final String? termDelimiter;
  final String? cardDelimiter;
  final bool? replaceExisting;

  @override
  List<Object?> get props => [
        rawText,
        termDelimiter,
        cardDelimiter,
        replaceExisting,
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

final class SmartImportCommitted extends SmartImportEvent {
  const SmartImportCommitted(this.moduleId);
  final String moduleId;

  @override
  List<Object?> get props => [moduleId];
}
