import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/api/api_client.dart';
import '../domain/upload_job.dart';

part 'upload_repository.g.dart';

@riverpod
UploadRepository uploadRepository(Ref ref) {
  return UploadRepository(ref.watch(dioProvider));
}

class UploadRepository {
  final Dio _dio;

  UploadRepository(this._dio);

  Future<String> uploadCsv(
    File file, {
    required void Function(int sent, int total) onProgress,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: file.path.split('/').last),
    });

    final response = await _dio.post<Map<String, dynamic>>(
      '/uploads',
      data: formData,
      onSendProgress: onProgress,
    );

    return response.data!['jobId'] as String;
  }

  Future<UploadJob> getJobStatus(String jobId) async {
    final response = await _dio.get<Map<String, dynamic>>('/uploads/$jobId/status');
    return UploadJob.fromJson(response.data!);
  }
}
