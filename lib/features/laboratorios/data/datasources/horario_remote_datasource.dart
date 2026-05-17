import 'package:dio/dio.dart';
import '../models/horario_model.dart';

abstract class HorarioRemoteDataSource { //Definimos el contrato que viajara para traer datos remotos
  Future<List<HorarioModel>> getHorariosByLab(int labId);
}

class HorarioRemoteDataSourceImpl implements HorarioRemoteDataSource { //Implementamos todo lo que prometimos en el contrato
  final Dio dio; //dio es una libreria que nos permite hacer peticiones a la API (internet)

  HorarioRemoteDataSourceImpl(this.dio);//Realizamos una inyeccion de dependencias donde alguien externo nos da lo que necesitamos

  @override //Estamos cumpliendo lo que prometimos en el conytraot
  Future<List<HorarioModel>> getHorariosByLab(int labId) async { //Aqui se hace la peticion a la API
    final response = await dio.get('/api/horarios/$labId'); // Await nos permite esperar a que la peticion termine y no pasar a lo siguientet

    return (response.data as List) //La respuesta de la API es una lista de JSON
        .map((json) => HorarioModel.fromJson(json))// map nos permite recorrer la lista y convertir cada JSON en un HorarioModel
        .toList();//Convierte todo en una lista de HorarioModel
  }
}