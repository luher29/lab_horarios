import 'package:connectivity_plus/connectivity_plus.dart';
import '../../data/datasources/horario_local_datasource.dart';
import '../../data/datasources/horario_remote_datasource.dart';
import '../../domain/entities/horario.dart';
import '../../domain/repositories/horario_repository.dart';

// declara la clase que implemeta el contrato global
//pide como requisitos tener el remote y  local
class HorarioRepositoryImpl implements HorariosRepository {
  final HorarioRemoteDataSource remoteDataSource;
  final HorarioLocalDataSource localDataSource;

  HorarioRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  //Verifica le estado de las conexiones si es none significa que el dispositivo tiene internet
  @override
  Future<List<Horario>> getHorariosByLab(int labId) async {
    final connectivity = await Connectivity().checkConnectivity();
    final tieneInternet = connectivity != ConnectivityResult.none;

    if (tieneInternet) {
      try {
        // Trae de la red y guarda en local
        final remotos = await remoteDataSource.getHorariosByLab(labId);
        await localDataSource.guardarHorarios(labId, remotos);
        return remotos;
      } catch (_) {
        // Si falla la red, usa caché
        return await localDataSource.getHorariosByLab(labId);
      }
    } else {
      // Sin internet: usa caché
      return await localDataSource.getHorariosByLab(labId);
    }
  }
  //si no hay internet usa el cache y va a la bd local
  @override
  Future<List<Horario>> getHorariosOffline(int labId) async {
    return await localDataSource.getHorariosByLab(labId);
  }
}