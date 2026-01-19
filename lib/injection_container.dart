import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import 'core/config/app_config.dart';
import 'core/network/api_client.dart';

import 'features/analyze/data/datasources/resume_remote_ds.dart';
import 'features/analyze/data/repositories/resume_repository_impl.dart';
import 'features/analyze/domain/repositories/resume_repository.dart';
import 'features/analyze/domain/usecases/analyze_resume.dart';
import 'features/analyze/domain/usecases/get_health.dart';
import 'features/analyze/presentation/bloc/analyze_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Core
  sl.registerLazySingleton(() => AppConfig.fromEnv());
  sl.registerLazySingleton(() => http.Client());
  sl.registerLazySingleton(() => ApiClient(
    client: sl(),
    baseUrl: sl<AppConfig>().baseUrl,
    apiKey: sl<AppConfig>().apiKey,
  ));

  // Data
  sl.registerLazySingleton<ResumeRemoteDataSource>(() => ResumeRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<ResumeRepository>(() => ResumeRepositoryImpl(sl()));

  // Usecases
  sl.registerLazySingleton(() => GetHealth(sl()));
  sl.registerLazySingleton(() => AnalyzeResume(sl()));

  // BLoC
  sl.registerFactory(() => AnalyzeBloc(
    getHealth: sl(),
    analyzeResume: sl(),
  ));
}

