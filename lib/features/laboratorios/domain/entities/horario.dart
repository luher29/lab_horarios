//Campos que devuelve la API
class Horario{
  final int id;
  final String materia;
  final String diaSemana;
  final String horaInicio;
  final String horaFin;
  final String maestro;
  final String grupoId;
//obliga que cuando cree un horario pase obligatoriamente todos los campos
  const Horario({
    required this.id,
    required this.materia,
    required this.diaSemana,
    required this.horaInicio,
    required this.horaFin,
    required this.maestro,
    required this.grupoId,
});
}