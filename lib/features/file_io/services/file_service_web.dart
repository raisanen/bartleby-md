// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:convert';
import 'dart:html' as html;

import 'package:file_picker/file_picker.dart';

import 'file_service.dart';

/// Creates the web-based file service
FileService createFileService() => FileServiceWeb();

/// Web implementation using dart:html for downloads
class FileServiceWeb implements FileService {
  @override
  bool get supportsDirectSave => false;

  @override
  Future<FileOperationResult> openFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: markdownExtensions,
        allowMultiple: false,
        withData: true, // Required for web to get file bytes
      );

      if (result == null || result.files.isEmpty) {
        return FileOperationResult.cancelled();
      }

      final file = result.files.first;
      final bytes = file.bytes;

      if (bytes == null) {
        return FileOperationResult.failure('Could not read file content');
      }

      final content = utf8.decode(bytes);

      // On web, we use the file name as a pseudo-path
      return FileOperationResult.success(
        filePath: file.name,
        content: content,
      );
    } catch (e) {
      return FileOperationResult.failure('Failed to open file: $e');
    }
  }

  @override
  Future<FileOperationResult> saveFile(String content, String filePath) async {
    // Web cannot overwrite files, so we always trigger a download
    return saveFileAs(content, suggestedName: filePath);
  }

  @override
  Future<FileOperationResult> saveFileAs(
    String content, {
    String? suggestedName,
  }) async {
    try {
      final fileName = suggestedName ?? defaultFileName;

      // Ensure .md extension
      String finalName = fileName;
      if (!markdownExtensions.any((ext) => finalName.endsWith('.$ext'))) {
        finalName = '$finalName.md';
      }

      // Create a blob and trigger download
      final bytes = utf8.encode(content);
      final blob = html.Blob([bytes], 'text/markdown');
      final url = html.Url.createObjectUrlFromBlob(blob);

      // Create an anchor element and trigger download
      final anchor = html.AnchorElement()
        ..href = url
        ..download = finalName
        ..style.display = 'none';

      html.document.body?.append(anchor);
      anchor.click();
      anchor.remove();

      // Clean up the object URL
      html.Url.revokeObjectUrl(url);

      return FileOperationResult.success(filePath: finalName);
    } catch (e) {
      return FileOperationResult.failure('Failed to download file: $e');
    }
  }
}
