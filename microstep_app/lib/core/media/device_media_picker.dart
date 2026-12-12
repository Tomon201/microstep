import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

class PickedDeviceFile {
  const PickedDeviceFile({
    required this.bytes,
    required this.fileName,
  });

  final Uint8List bytes;
  final String fileName;
}

class PickedTextDocument {
  const PickedTextDocument({
    required this.content,
    required this.fileName,
    required this.bytes,
  });

  final String content;
  final String fileName;
  final Uint8List bytes;
}

/// Cross-platform media and document picker supporting Android/iOS camera &
/// gallery (`image_picker`) and Web/Desktop file dialogs (`file_picker`).
class DeviceMediaPicker {
  DeviceMediaPicker({ImagePicker? imagePicker})
      : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;

  bool get supportsCamera =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  bool get _isMobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<PickedDeviceFile?> pickImageFromGalleryOrFile() async {
    if (!_isMobile) {
      final files = await FilePicker.pickFiles(type: FileType.image);
      if (files.isEmpty) return null;
      final file = files.first;
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) return null;
      return PickedDeviceFile(bytes: bytes, fileName: file.name);
    }

    final xfile = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      imageQuality: 88,
    );
    if (xfile == null) return null;
    final bytes = await xfile.readAsBytes();
    if (bytes.isEmpty) return null;
    return PickedDeviceFile(bytes: bytes, fileName: xfile.name);
  }

  Future<PickedDeviceFile?> pickImageFromCamera() async {
    if (!supportsCamera) {
      return pickImageFromGalleryOrFile();
    }
    final xfile = await _imagePicker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1920,
      imageQuality: 88,
    );
    if (xfile == null) return null;
    final bytes = await xfile.readAsBytes();
    if (bytes.isEmpty) return null;
    return PickedDeviceFile(bytes: bytes, fileName: xfile.name);
  }

  Future<PickedTextDocument?> pickTextDocument({
    List<String> allowedExtensions = const ['txt', 'csv', 'md'],
  }) async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
    );
    if (files.isEmpty) return null;
    final file = files.first;
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) return null;
    final content = utf8.decode(bytes, allowMalformed: true);
    return PickedTextDocument(
      content: content,
      fileName: file.name,
      bytes: bytes,
    );
  }
}
