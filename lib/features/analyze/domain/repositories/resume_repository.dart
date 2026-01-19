// lib/features/analyze/domain/repositories/resume_repository.dart
import 'dart:typed_data';
import '../entities/analyze_response.dart';

abstract class ResumeRepository {
  Future<String> health();
  Future<AnalyzeResponse> analyze({
    required Uint8List resumeBytes,
    required String resumeFilename,
    Uint8List? jdBytes,
    String? jdFilename,
    String? jdText,
  });
}

