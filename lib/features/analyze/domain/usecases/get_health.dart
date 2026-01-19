// lib/features/analyze/domain/usecases/get_health.dart
import '../repositories/resume_repository.dart';

class GetHealth {
  final ResumeRepository repo;
  GetHealth(this.repo);

  Future<String> call() => repo.health();
}

