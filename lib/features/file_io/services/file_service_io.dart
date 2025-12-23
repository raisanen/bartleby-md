import 'dart:io';

import 'package:file_picker/file_picker.dart';

import 'file_service.dart';

/// Creates the IO-based file service for desktop platforms
FileService createFileService() => FileServiceIO();

/// Desktop (Windows/macOS/Linux) implementation using dart:io
class FileServiceIO implements FileService {
  @override
  bool get supportsDirectSave => true;

  @override
  Future<FileOperationResult> openFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: markdownExtensions,
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        return FileOperationResult.cancelled();
      }

      final file = result.files.first;
      final filePath = file.path;

      if (filePath == null) {
        return FileOperationResult.failure('Could not access file path');
      }

      final content = await File(filePath).readAsString();

      return FileOperationResult.success(
        filePath: filePath,
        content: content,
      );
    } catch (e) {
      return FileOperationResult.failure('Failed to open file: $e');
    }
  }

  @override
  Future<FileOperationResult> saveFile(String content, String filePath) async {
    try {
      final file = File(filePath);
      await file.writeAsString(content);

      return FileOperationResult.success(filePath: filePath);
    } catch (e) {
      return FileOperationResult.failure('Failed to save file: $e');
    }
  }

  @override
  Future<FileOperationResult> saveFileAs(
    String content, {
    String? suggestedName,
  }) async {
    try {
      final result = await FilePicker.platform.saveFile(
        dialogTitle: 'Save As',
        fileName: suggestedName ?? defaultFileName,
        type: FileType.custom,
        allowedExtensions: markdownExtensions,
      );

      if (result == null) {
        return FileOperationResult.cancelled();
      }

      // Ensure .md extension
      String filePath = result;
      if (!markdownExtensions.any((ext) => filePath.endsWith('.$ext'))) {
        filePath = '$filePath.md';
      }

      final file = File(filePath);
      await file.writeAsString(content);

      return FileOperationResult.success(filePath: filePath);
    } catch (e) {
      return FileOperationResult.failure('Failed to save file: $e');
    }
  }
}
