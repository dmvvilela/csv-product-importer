// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'upload_job.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UploadJob _$UploadJobFromJson(Map<String, dynamic> json) => _UploadJob(
  jobId: json['jobId'] as String,
  filename: json['filename'] as String,
  status: json['status'] as String,
  totalRows: (json['totalRows'] as num?)?.toInt(),
  processedRows: (json['processedRows'] as num?)?.toInt() ?? 0,
  skippedRows: (json['skippedRows'] as num?)?.toInt() ?? 0,
  progress: (json['progress'] as num?)?.toInt() ?? 0,
  errorMessage: json['errorMessage'] as String?,
  completedAt: json['completedAt'] as String?,
);

Map<String, dynamic> _$UploadJobToJson(_UploadJob instance) =>
    <String, dynamic>{
      'jobId': instance.jobId,
      'filename': instance.filename,
      'status': instance.status,
      'totalRows': instance.totalRows,
      'processedRows': instance.processedRows,
      'skippedRows': instance.skippedRows,
      'progress': instance.progress,
      'errorMessage': instance.errorMessage,
      'completedAt': instance.completedAt,
    };
