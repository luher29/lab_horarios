abstract class LabEvent {}

class LoadHorarios implements LabEvent {
  final int labId;
  LoadHorarios(this.labId);
}

class LoadAllHorarios implements LabEvent {}

class CambiarDia implements LabEvent {
  final int delta; // -1 día anterior, +1 día siguiente
  CambiarDia(this.delta);
}