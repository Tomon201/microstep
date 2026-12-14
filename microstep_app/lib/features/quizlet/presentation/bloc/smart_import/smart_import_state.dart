import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../../../../../core/config/app_config.dart';
import '../../../domain/entities/quizlet_entities.dart';

enum SmartImportStatus { editing, previewingFile, committing, committed, error }

final class SmartImportState extends Equatable {
  const SmartImportState({
    this.rawText = '',
    this.termDelimiter = AppConfig.defaultTermDelimiter,
    this.cardDelimiter = AppConfig.defaultCardDelimiter,
    this.replaceExisting = false,
    this.smartCleanup = true,
    this.selectedFileBytes,
    this.selectedFileName,
    this.preview = const SmartImportPreviewEntity(parsedCount: 0),
    this.status = SmartImportStatus.editing,
    this.updatedModule,
    this.errorMessage,
  });

  final String rawText;
  final String termDelimiter;
  final String cardDelimiter;
  final bool replaceExisting;
  final bool smartCleanup;
  final Uint8List? selectedFileBytes;
  final String? selectedFileName;
  final SmartImportPreviewEntity preview;
  final SmartImportStatus status;
  final ModuleDetailEntity? updatedModule;
  final String? errorMessage;

  bool get hasSelectedFile =>
      selectedFileBytes != null && selectedFileName != null;

  bool get canCommit =>
      preview.parsedCount > 0 && status != SmartImportStatus.committing;

  SmartImportState copyWith({
    String? rawText,
    String? termDelimiter,
    String? cardDelimiter,
    bool? replaceExisting,
    bool? smartCleanup,
    Uint8List? selectedFileBytes,
    String? selectedFileName,
    bool clearSelectedFile = false,
    SmartImportPreviewEntity? preview,
    SmartImportStatus? status,
    ModuleDetailEntity? updatedModule,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SmartImportState(
      rawText: rawText ?? this.rawText,
      termDelimiter: termDelimiter ?? this.termDelimiter,
      cardDelimiter: cardDelimiter ?? this.cardDelimiter,
      replaceExisting: replaceExisting ?? this.replaceExisting,
      smartCleanup: smartCleanup ?? this.smartCleanup,
      selectedFileBytes: clearSelectedFile
          ? null
          : (selectedFileBytes ?? this.selectedFileBytes),
      selectedFileName: clearSelectedFile
          ? null
          : (selectedFileName ?? this.selectedFileName),
      preview: preview ?? this.preview,
      status: status ?? this.status,
      updatedModule: updatedModule ?? this.updatedModule,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        rawText,
        termDelimiter,
        cardDelimiter,
        replaceExisting,
        smartCleanup,
        selectedFileBytes,
        selectedFileName,
        preview,
        status,
        updatedModule,
        errorMessage,
      ];
}
