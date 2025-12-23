import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../editor/providers/document_provider.dart';
import '../services/file_service.dart';

/// Provider for the file service instance
final fileServiceProvider = Provider<FileService>((ref) {
  return FileService();
});

/// Provider for file operations that interact with document state
class FileOperationsNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  final FileService _fileService;

  FileOperationsNotifier(this._ref, this._fileService)
      : super(const AsyncValue.data(null));

  /// Opens a file and loads its content into the document
  Future<bool> openFile() async {
    state = const AsyncValue.loading();

    final result = await _fileService.openFile();

    if (result.wasCancelled) {
      state = const AsyncValue.data(null);
      return false;
    }

    if (!result.success) {
      state = AsyncValue.error(
        result.errorMessage ?? 'Unknown error',
        StackTrace.current,
      );
      return false;
    }

    // Load content into document provider
    _ref.read(documentProvider.notifier).loadFromFile(
          result.content!,
          result.filePath!,
        );

    state = const AsyncValue.data(null);
    return true;
  }

  /// Saves the current document
  /// If no file path exists, triggers Save As
  Future<bool> save() async {
    final docState = _ref.read(documentProvider);

    // If it's a new document or we're on web, use Save As
    if (docState.isNewDocument || !_fileService.supportsDirectSave) {
      return saveAs();
    }

    state = const AsyncValue.loading();

    final result = await _fileService.saveFile(
      docState.content,
      docState.filePath!,
    );

    if (!result.success) {
      state = AsyncValue.error(
        result.errorMessage ?? 'Unknown error',
        StackTrace.current,
      );
      return false;
    }

    // Mark document as clean
    _ref.read(documentProvider.notifier).markClean();

    state = const AsyncValue.data(null);
    return true;
  }

  /// Forces a Save As dialog
  Future<bool> saveAs() async {
    final docState = _ref.read(documentProvider);

    state = const AsyncValue.loading();

    final result = await _fileService.saveFileAs(
      docState.content,
      suggestedName: docState.fileName,
    );

    if (result.wasCancelled) {
      state = const AsyncValue.data(null);
      return false;
    }

    if (!result.success) {
      state = AsyncValue.error(
        result.errorMessage ?? 'Unknown error',
        StackTrace.current,
      );
      return false;
    }

    // Update document with new file path
    _ref.read(documentProvider.notifier).setFilePath(result.filePath!);

    state = const AsyncValue.data(null);
    return true;
  }

  /// Creates a new empty document
  void newDocument() {
    _ref.read(documentProvider.notifier).newDocument();
  }

  /// Whether the platform supports direct file saving
  bool get supportsDirectSave => _fileService.supportsDirectSave;
}

/// Provider for file operations
final fileOperationsProvider =
    StateNotifierProvider<FileOperationsNotifier, AsyncValue<void>>((ref) {
  final fileService = ref.watch(fileServiceProvider);
  return FileOperationsNotifier(ref, fileService);
});
