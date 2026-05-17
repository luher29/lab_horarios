
import '../entities/horario.dart';

//Define que puede hacer el repositorio se complementa con data
abstract class HorariosRepository{ //Definimos un contrato
  // Nos va a devolver una lista de horarios, haremos la peticion de que nos devuelva los horarios de un laboratorio especifico
  Future<List<Horario>> getHorariosByLab(int labId);
  Future<List<Horario>> getHorariosOffline(int labId);

}