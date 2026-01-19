// lib/features/analyze/domain/usecases/analyze_resume.dart
import 'dart:typed_data';
import '../entities/analyze_response.dart';
import '../repositories/resume_repository.dart';

class AnalyzeResume {
  final ResumeRepository repo;
  AnalyzeResume(this.repo);

  Future<AnalyzeResponse> call({
    required Uint8List resumeBytes,
    required String resumeFilename,
    Uint8List? jdBytes,
    String? jdFilename,
    String? jdText,
  }) {
    return repo.analyze(
      resumeBytes: resumeBytes,
      resumeFilename: resumeFilename,
      jdBytes: jdBytes,
      jdFilename: jdFilename,
      jdText: jdText,
    );
  }
}

