// lib/features/analyze/presentation/bloc/analyze_event.dart
import 'dart:typed_data';
import 'package:equatable/equatable.dart';

class PickedDoc extends Equatable {
  final Uint8List bytes;
  final String filename;

  const PickedDoc({required this.bytes, required this.filename});

  @override
  List<Object?> get props => [bytes, filename];
}

sealed class AnalyzeEvent extends Equatable {
  const AnalyzeEvent();
  @override
  List<Object?> get props => [];
}

class HealthRequested extends AnalyzeEvent {}

class ResumeSelected extends AnalyzeEvent {
  final PickedDoc resume;
  const ResumeSelected(this.resume);

  @override
  List<Object?> get props => [resume];
}

class JdSelected extends AnalyzeEvent {
  final PickedDoc jd;
  const JdSelected(this.jd);

  @override
  List<Object?> get props => [jd];
}

class JdCleared extends AnalyzeEvent {}

class AnalyzeSubmitted extends AnalyzeEvent {
  final String? jdText;
  const AnalyzeSubmitted({this.jdText});

  @override
  List<Object?> get props => [jdText];
}

class ResetPressed extends AnalyzeEvent {}

