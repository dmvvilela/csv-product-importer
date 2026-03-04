import 'dart:async';
import 'dart:io';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/upload_repository.dart';
import '../../domain/upload_job.dart';

part 'upload_notifier.freezed.dart';
part 'upload_notifier.g.dart';

@freezed
sealed class UploadState with _$UploadState {
  const factory UploadState.idle() = UploadIdle;
  const factory UploadState.uploading({@Default(0) int uploadProgress}) = UploadUploading;
  const factory UploadState.processing({required UploadJob job}) = UploadProcessing;
  const factory UploadState.done({required UploadJob job}) = UploadDone;
  const factory UploadState.error({required String message}) = UploadError;
}

@riverpod
class UploadNotifier extends _$UploadNotifier {
  Timer? _pollTimer;

  @override
  UploadState build() {
    // Cancel any active poll timer when the provider is disposed
    ref.onDispose(() => _pollTimer?.cancel());
    return const UploadState.idle();
  }

  Future<void> upload(File file) async {
    state = const UploadState.uploading(uploadProgress: 0);
    final repo = ref.read(uploadRepositoryProvider);

    try {
      final jobId = await repo.uploadCsv(
        file,
        onProgress: (sent, total) {
          if (total > 0) {
            state = UploadState.uploading(uploadProgress: ((sent / total) * 100).round());
          }
        },
      );

      _startPolling(jobId);
    } catch (e) {
      state = UploadState.error(message: e.toString());
    }
  }

  void _startPolling(String jobId) {
    _pollTimer = Timer.periodic(const Duration(milliseconds: 1500), (_) async {
      try {
        final repo = ref.read(uploadRepositoryProvider);
        final job = await repo.getJobStatus(jobId);
        state = UploadState.processing(job: job);

        if (job.status == 'completed') {
          _pollTimer?.cancel();
          state = UploadState.done(job: job);
        } else if (job.status == 'failed') {
          _pollTimer?.cancel();
          state = UploadState.error(message: job.errorMessage ?? 'Processing failed');
        }
      } catch (e) {
        _pollTimer?.cancel();
        state = UploadState.error(message: 'Failed to get job status');
      }
    });
  }

  void reset() {
    _pollTimer?.cancel();
    state = const UploadState.idle();
  }
}
