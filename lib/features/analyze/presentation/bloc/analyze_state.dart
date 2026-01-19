// lib/features/analyze/presentation/bloc/analyze_state.dart
import 'package:equatable/equatable.dart';
import '../../domain/entities/analyze_response.dart';
import 'analyze_event.dart';

enum AnalyzeStatus { idle, loading, success, failure }

class AnalyzeState extends Equatable {
  final String? health;
  final PickedDoc? resume;
  final PickedDoc? jd;
  final AnalyzeStatus status;
  final AnalyzeResponse? result;
  final String? error;

  const AnalyzeState({
    required this.health,
    required this.resume,
    required this.jd,
    required this.status,
    required this.result,
    required this.error,
  });

  factory AnalyzeState.initial() => const AnalyzeState(
    health: null,
    resume: null,
    jd: null,
    status: AnalyzeStatus.idle,
    result: null,
    error: null,
  );

  AnalyzeState copyWith({
    String? health,
    PickedDoc? resume,
    PickedDoc? jd,
    AnalyzeStatus? status,
    AnalyzeResponse? result,
    String? error,
    bool clearJd = false,
    bool clearResult = false,
    bool clearError = false,
  }) {
    return AnalyzeState(
      health: health ?? this.health,
      resume: resume ?? this.resume,
      jd: clearJd ? null : (jd ?? this.jd),
      status: status ?? this.status,
      result: clearResult ? null : (result ?? this.result),
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [health, resume, jd, status, result, error];
}

