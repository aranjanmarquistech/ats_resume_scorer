// lib/features/analyze/presentation/bloc/analyze_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../domain/usecases/analyze_resume.dart';
import '../../domain/usecases/get_health.dart';
import 'analyze_event.dart';
import 'analyze_state.dart';

class AnalyzeBloc extends Bloc<AnalyzeEvent, AnalyzeState> {
  final GetHealth getHealth;
  final AnalyzeResume analyzeResume;

  AnalyzeBloc({required this.getHealth, required this.analyzeResume})
      : super(AnalyzeState.initial()) {
    on<HealthRequested>(_onHealth);
    on<ResumeSelected>((e, emit) => emit(state.copyWith(resume: e.resume, clearResult: true, clearError: true)));
    on<JdSelected>((e, emit) => emit(state.copyWith(jd: e.jd, clearResult: true, clearError: true)));
    on<JdCleared>((e, emit) => emit(state.copyWith(clearJd: true, clearResult: true, clearError: true)));
    on<ResetPressed>((e, emit) => emit(AnalyzeState.initial()));
    on<AnalyzeSubmitted>(_onAnalyze);
  }

  Future<void> _onHealth(HealthRequested event, Emitter<AnalyzeState> emit) async {
    try {
      final h = await getHealth();
      emit(state.copyWith(health: h, clearError: true));
    } catch (e) {
      emit(state.copyWith(error: e.toString(), clearError: false));
    }
  }

  Future<void> _onAnalyze(AnalyzeSubmitted event, Emitter<AnalyzeState> emit) async {
    final resume = state.resume;
    if (resume == null) {
      emit(state.copyWith(status: AnalyzeStatus.failure, error: 'Pick a resume first.'));
      return;
    }

    emit(state.copyWith(status: AnalyzeStatus.loading, clearError: true));

    try {
      final result = await analyzeResume(
        resumeBytes: resume.bytes,
        resumeFilename: resume.filename,
        jdBytes: state.jd?.bytes,
        jdFilename: state.jd?.filename,
        jdText: event.jdText,
      );
      emit(state.copyWith(status: AnalyzeStatus.success, result: result, clearError: true));
    } on Failure catch (f) {
      emit(state.copyWith(status: AnalyzeStatus.failure, error: f.message));
    } catch (e) {
      emit(state.copyWith(status: AnalyzeStatus.failure, error: e.toString()));
    }
  }
}

