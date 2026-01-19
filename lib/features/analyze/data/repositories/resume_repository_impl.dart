// lib/features/analyze/data/repositories/resume_repository_impl.dart
import 'dart:typed_data';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/analyze_response.dart';
import '../../domain/repositories/resume_repository.dart';
import '../datasources/resume_remote_ds.dart';

class ResumeRepositoryImpl implements ResumeRepository {
  final ResumeRemoteDataSource remote;

  ResumeRepositoryImpl(this.remote);

  @override
  Future<String> health() async {
    try {
      return await remote.health();
    } on ApiException catch (e) {
      throw Failure(e.message);
    } catch (e) {
      throw Failure(e.toString());
    }
  }

  @override
  Future<AnalyzeResponse> analyze({
    required Uint8List resumeBytes,
    required String resumeFilename,
    Uint8List? jdBytes,
    String? jdFilename,
    String? jdText,
  }) async {
    try {
      return await remote.analyze(
        resumeBytes: resumeBytes,
        resumeFilename: resumeFilename,
        jdBytes: jdBytes,
        jdFilename: jdFilename,
        jdText: jdText,
      );
    } on ApiException catch (e) {
      throw Failure(e.message);
    } catch (e) {
      throw Failure(e.toString());
    }
  }
}

