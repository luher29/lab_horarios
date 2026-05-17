import 'package:lab_horarios/features/laboratorios/domain/repositories/horario_repository.dart';

import '../entities/horario.dart';
//Definimos la accion de caso de uso
//Este caso obtener los horarios por laboratorio
class GetHorariosLab{
   final HorariosRepository repository; //creamos el repositorio()
   GetHorariosLab(this.repository); //Se lo asignamos a la clase GetHorariosLab
   Future<List<Horario>> call(int labId) async{ //Llamamos a la funcion call y le pasamos el laboratorio
      return await repository.getHorariosByLab(labId); // Le decimos al asistente que busque los horarios por laboratorio y que los devuelva
   }
}