import 'package:freezed_annotation/freezed_annotation.dart';

part 'upload_job.freezed.dart';
part 'upload_job.g.dart';

@freezed
abstract class UploadJob with _$UploadJob {
  const factory UploadJob({
    required String jobId,
    required String filename,
    required String status,
    int? totalRows,
    @Default(0) int processedRows,
    @Default(0) int skippedRows,
    @Default(0) int progress,
    String? errorMessage,
    String? completedAt,
  }) = _UploadJob;

  factory UploadJob.fromJson(Map<String, dynamic> json) => _$UploadJobFromJson(json);
}
