import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/horario.dart';
import '../../domain/usecases/get_horarios_lab.dart';
import 'lab_event.dart';
import 'lab_state.dart';

class LabBloc extends Bloc<LabEvent, LabState> {
  final GetHorariosLab getHorariosLab;

  // Guardamos los horarios en memoria para no repetir llamadas al cambiar día
  Map<int, List<Horario>> _horariosEnMemoria = {};
  DateTime _diaSeleccionado = DateTime.now();

  LabBloc({required this.getHorariosLab}) : super(LabInitial()) {
    on<LoadHorarios>(_onLoadHorarios);
    on<LoadAllHorarios>(_onLoadAllHorarios);
    on<CambiarDia>(_onCambiarDia);
  }

  Future<void> _onLoadHorarios(
      LoadHorarios event, Emitter<LabState> emit) async {
    emit(LabLoading());
    try {
      final connectivity = await Connectivity().checkConnectivity();
      final desdeCache = connectivity == ConnectivityResult.none;
      final horarios = await getHorariosLab(event.labId);
      _diaSeleccionado = DateTime.now();
      emit(LabLoaded(
        horarios: horarios,
        diaSeleccionado: _diaSeleccionado,
        desdeCache: desdeCache,
      ));
    } catch (e) {
      emit(LabError(e.toString()));
    }
  }

  Future<void> _onLoadAllHorarios(
      LoadAllHorarios event, Emitter<LabState> emit) async {
    emit(LabLoading());
    try {
      final connectivity = await Connectivity().checkConnectivity();
      final desdeCache = connectivity == ConnectivityResult.none;

      final resultados = await Future.wait([
        getHorariosLab(1),
        getHorariosLab(2),
        getHorariosLab(3),
        getHorariosLab(4),
      ]);

      _horariosEnMemoria = {
        1: resultados[0],
        2: resultados[1],
        3: resultados[2],
        4: resultados[3],
      };

      emit(LabAllLoaded(
        horariosPorLab: _horariosEnMemoria,
        desdeCache: desdeCache,
      ));
    } catch (e) {
      emit(LabError(e.toString()));
    }
  }

  Future<void> _onCambiarDia(
      CambiarDia event, Emitter<LabState> emit) async {
    _diaSeleccionado = _diaSeleccionado.add(Duration(days: event.delta));

    final current = state;
    if (current is LabLoaded) {
      emit(LabLoaded(
        horarios: current.horarios,
        diaSeleccionado: _diaSeleccionado,
        desdeCache: current.desdeCache,
      ));
    }
  }
}