import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart'; // <─── AGREGADO
import 'package:lab_horarios/features/laboratorios/data/datasources/horario_local_datasource.dart';
import 'package:lab_horarios/features/laboratorios/presentation/bloc/lab_bloc.dart';
import '../../features/laboratorios/data/datasources/horario_remote_datasource.dart';
import '../../features/laboratorios/data/repositories/horario_repository_impl.dart';
import '../../features/laboratorios/domain/repositories/horario_repository.dart';
import '../../features/laboratorios/domain/usecases/get_horarios_lab.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Bloc
  sl.registerFactory(() => LabBloc(getHorariosLab: sl()));

  // Use cases
  sl.registerLazySingleton(() => GetHorariosLab(sl()));

  // Repository
  sl.registerLazySingleton<HorariosRepository>(
        () => HorarioRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<HorarioRemoteDataSource>(
          () => HorarioRemoteDataSourceImpl(sl()));

  sl.registerLazySingleton<HorarioLocalDataSource>(
          () => HorarioLocalDataSourceImpl());

  // Dio
  sl.registerLazySingleton(() => Dio(BaseOptions(
    // MODIFICADO: Lee la URL del archivo secreto de forma interna y ultra segura.
    // Además arreglamos el problema del '/api/horarios/' duplicado para que conecte bien.
    baseUrl: dotenv.env['API_BASE_URL'] ?? 'https://url-de-respaldo.com/', //*falta poner la url hosteada
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 10),
  )));
}