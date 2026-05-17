import '../../domain/entities/horario.dart';

class HorarioModel extends Horario{
  const HorarioModel({ //envia datos a la clase Padre Horario (super) y que cada campo es obligatorio y no puede estar vacio
    required super.id,
    required super.materia,
    required super.diaSemana,
    required super.horaInicio,
    required super.horaFin,
    required super.maestro,
    required super.grupoId,
});
  //Constructor que recibe datos del JSON
  factory HorarioModel.fromJson(Map<String, dynamic> json) {
    return HorarioModel(
      id: json['id'],
      materia: json['materia'],
      diaSemana: json['dia_semana'],
      horaInicio: json['hora_inicio'],
      horaFin: json['hora_fin'],
      maestro: json['maestro'],
      grupoId: json['grupo_id'],
    );
  }
}