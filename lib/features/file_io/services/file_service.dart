import 'dart:async';

import 'package:file_picker/file_picker.dart';

// Conditional imports for platform-specific code
import 'file_service_stub.dart'
    if (dart.library.io) 'file_service_io.dart'
    if (dart.library.html) 'file_service_web.dart' as platform;

/// Result of a file operation
class FileOperationResult {
  final bool success;
  final String? filePath;
  final String? content;
  final String? errorMessage;

  const FileOperationResult({
    required this.success,
    this.filePath,
    this.content,
    this.errorMessage,
  });

  factory FileOperationResult.success({String? filePath, String? content}) {
    return FileOperationResult(
      success: true,
      filePath: filePath,
      content: content,
    );
  }

  factory FileOperationResult.failure(String message) {
    return FileOperationResult(
      success: false,
      errorMessage: message,
    );
  }

  factory FileOperationResult.cancelled() {
    return const FileOperationResult(
      success: false,
      errorMessage: null, // null error means user cancelled
    );
  }

  bool get wasCancelled => !success && errorMessage == null;
}

/// Platform-agnostic file service interface
abstract class FileService {
  /// Opens a file picker and returns the file content
  Future<FileOperationResult> openFile();

  /// Saves content to a specific path (desktop only)
  Future<FileOperationResult> saveFile(String content, String filePath);

  /// Opens a "Save As" dialog and saves the content
  Future<FileOperationResult> saveFileAs(String content, {String? suggestedName});

  /// Whether the platform supports direct file saving (vs download)
  bool get supportsDirectSave;

  /// Factory constructor to get platform-specific implementation
  factory FileService() => platform.createFileService();
}

/// Allowed file extensions for markdown files
const List<String> markdownExtensions = ['md', 'markdown', 'txt'];

/// Default file name for new documents
const String defaultFileName = 'untitled.md';

/// File type filter for file picker
FileType get markdownFileType => FileType.custom;
