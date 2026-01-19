// lib/features/analyze/data/datasources/resume_remote_ds.dart
import 'dart:typed_data';
import '../../../../core/network/api_client.dart';
import '../models/analyze_response_model.dart';

abstract class ResumeRemoteDataSource {
  Future<String> health();
  Future<AnalyzeResponseModel> analyze({
    required Uint8List resumeBytes,
    required String resumeFilename,
    Uint8List? jdBytes,
    String? jdFilename,
    String? jdText,
  });
}

class ResumeRemoteDataSourceImpl implements ResumeRemoteDataSource {
  final ApiClient api;

  ResumeRemoteDataSourceImpl(this.api);

  @override
  Future<String> health() async {
    final json = await api.getJson('/health');
    return (json['status'] ?? 'ok').toString();
  }

  @override
  Future<AnalyzeResponseModel> analyze({
    required Uint8List resumeBytes,
    required String resumeFilename,
    Uint8List? jdBytes,
    String? jdFilename,
    String? jdText,
  }) async {
    final json = await api.postMultipart(
      path: '/analyze',
      resumeBytes: resumeBytes,
      resumeFilename: resumeFilename,
      jdBytes: jdBytes,
      jdFilename: jdFilename,
      jdText: jdText,
    );
    return AnalyzeResponseModel.fromJson(json);
  }
}

