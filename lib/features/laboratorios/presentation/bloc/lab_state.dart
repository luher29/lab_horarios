import '../../domain/entities/horario.dart';

abstract class LabState {}

class LabInitial extends LabState {}

class LabLoading extends LabState {}

class LabLoaded extends LabState {
  final List<Horario> horarios;
  final DateTime diaSeleccionado;
  final bool desdeCache;

  LabLoaded({
    required this.horarios,
    required this.diaSeleccionado,
    this.desdeCache = false,
  });
}

class LabAllLoaded extends LabState {
  final Map<int, List<Horario>> horariosPorLab;
  final bool desdeCache;

  LabAllLoaded({
    required this.horariosPorLab,
    this.desdeCache = false,
  });
}

class LabError extends LabState {
  final String message;
  LabError(this.message);
}