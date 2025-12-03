import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:finance_copilot/data/remote/api_client.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

final uploadProvider = StateNotifierProvider<UploadNotifier, UploadState>((ref) {
  return UploadNotifier(ref.read(apiClientProvider));
});

class UploadState {
  final bool isUploading;
  final double progress;
  final String? extractedText;
  final String? error;
  final String? jobId;

  UploadState({
    this.isUploading = false,
    this.progress = 0.0,
    this.extractedText,
    this.error,
    this.jobId,
  });

  UploadState copyWith({
    bool? isUploading,
    double? progress,
    String? extractedText,
    String? error,
    String? jobId,
  }) {
    return UploadState(
      isUploading: isUploading ?? this.isUploading,
      progress: progress ?? this.progress,
      extractedText: extractedText ?? this.extractedText,
      error: error,
      jobId: jobId ?? this.jobId,
    );
  }
}

class UploadNotifier extends StateNotifier<UploadState> {
  final ApiClient _apiClient;
  final ImagePicker _imagePicker = ImagePicker();

  UploadNotifier(this._apiClient) : super(UploadState());

  Future<String?> uploadPdf() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result == null || result.files.single.path == null) {
        return null;
      }

      state = state.copyWith(isUploading: true, progress: 0.0, error: null);

      final file = await MultipartFile.fromFile(
        result.files.single.path!,
        filename: result.files.single.name,
      );

      final response = await _apiClient.uploadPdf(file);

      state = state.copyWith(
        isUploading: false,
        progress: 1.0,
        extractedText: response['extracted_text'] as String?,
        jobId: response['job_id'] as String?,
      );

      return response['extracted_text'] as String?;
    } catch (e) {
      state = state.copyWith(
        isUploading: false,
        error: e.toString(),
      );
      return null;
    }
  }

  Future<String?> uploadImage() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image == null) {
        return null;
      }

      state = state.copyWith(isUploading: true, progress: 0.0, error: null);

      final file = await MultipartFile.fromFile(
        image.path,
        filename: image.name,
      );

      final response = await _apiClient.uploadImage(file);

      state = state.copyWith(
        isUploading: false,
        progress: 1.0,
        extractedText: response['extracted_text'] as String?,
        jobId: response['job_id'] as String?,
      );

      return response['extracted_text'] as String?;
    } catch (e) {
      state = state.copyWith(
        isUploading: false,
        error: e.toString(),
      );
      return null;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void reset() {
    state = UploadState();
  }
}

