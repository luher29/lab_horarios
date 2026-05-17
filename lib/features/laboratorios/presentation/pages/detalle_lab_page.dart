import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection_container.dart';
import '../bloc/lab_bloc.dart';
import '../bloc/lab_event.dart';
import '../bloc/lab_state.dart';
import '../../domain/entities/horario.dart';

// Constantes globales del archivo
const _dias = [
  'Domingo', 'Lunes', 'Martes',
  'Miércoles', 'Jueves', 'Viernes', 'Sábado'
];
const _meses = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun',
  'jul', 'ago', 'sep', 'oct', 'nov', 'dic'
];

class DetalleLab extends StatelessWidget {
  final int labId;
  final String labNombre;
  final Color labColor;

  const DetalleLab({
    super.key,
    required this.labId,
    required this.labNombre,
    required this.labColor,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LabBloc>()..add(LoadHorarios(labId)),
      child: _DetalleView(
        labNombre: labNombre,
        labColor: labColor,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _DetalleView extends StatelessWidget {
  final String labNombre;
  final Color labColor;

  const _DetalleView({
    required this.labNombre,
    required this.labColor,
  });

  bool _esHoy(DateTime fecha) {
    final now = DateTime.now();
    return fecha.year == now.year &&
        fecha.month == now.month &&
        fecha.day == now.day;
  }

  bool _esClaseActiva(Horario h) {
    final now = DateTime.now();
    final diaHoy = _dias[now.weekday % 7];
    if (h.diaSemana != diaHoy) return false;
    final ini = _toMin(h.horaInicio);
    final fin = _toMin(h.horaFin);
    final ahora = now.hour * 60 + now.minute;
    return ahora >= ini && ahora < fin;
  }

  int _toMin(String hora) {
    final p = hora.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: BlocBuilder<LabBloc, LabState>(
        builder: (context, state) {
          final esLoading = state is LabLoading;
          final diaSeleccionado =
          state is LabLoaded ? state.diaSeleccionado : DateTime.now();
          final horarios =
          state is LabLoaded ? state.horarios : <Horario>[];
          final desdeCache =
          state is LabLoaded ? state.desdeCache : false;

          final diaStr = _dias[diaSeleccionado.weekday % 7];
          final horariosDelDia = horarios
              .where((h) => h.diaSemana == diaStr)
              .toList()
            ..sort((a, b) => a.horaInicio.compareTo(b.horaInicio));

          return Column(
            children: [
              _buildHeader(context, diaSeleccionado),
              if (desdeCache)
                Container(
                  width: double.infinity,
                  color: const Color(0xFFFFF3E0),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  child: Row(
                    children: const [
                      Icon(Icons.wifi_off_rounded,
                          size: 14, color: Color(0xFFF57C00)),
                      SizedBox(width: 6),
                      Text(
                        'Sin conexión — mostrando datos guardados',
                        style: TextStyle(
                            fontSize: 11, color: Color(0xFFF57C00)),
                      ),
                    ],
                  ),
                ),
              _buildNavDias(context, diaSeleccionado),
              Expanded(
                child: esLoading
                    ? const Center(
                  child: CircularProgressIndicator(
                      color: Color(0xFF1A1F2E)),
                )
                    : state is LabError
                    ? _buildError()
                    : _buildHorarios(horariosDelDia),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context, DateTime dia) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D1B3E), Color(0xFF1A3A6B)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.arrow_back_ios_rounded,
                    color: Color(0xFF8892B0), size: 16),
                SizedBox(width: 4),
                Text('Laboratorios',
                    style: TextStyle(
                        color: Color(0xFF8892B0), fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(labNombre,
              style: const TextStyle(
                  fontSize: 12, color: Color(0xFF8892B0))),
          const Text(
            'Horario',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          if (_esHoy(dia))
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF1E3A5F),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6, height: 6,
                    decoration: const BoxDecoration(
                      color: Color(0xFF4CAF50),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text('Hoy',
                      style: TextStyle(
                          fontSize: 12, color: Color(0xFF8892B0))),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ── Navegador de días ───────────────────────────────────────────────────────
  Widget _buildNavDias(BuildContext context, DateTime dia) {
    final esHoy = _esHoy(dia);
    final nombreDia = _dias[dia.weekday % 7];
    final fecha = '${dia.day} ${_meses[dia.month - 1]}';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: const Color(0xFFE8ECF0), width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _NavBtn(
            icon: Icons.chevron_left_rounded,
            onTap: () => context.read<LabBloc>().add(CambiarDia(-1)),
          ),
          Expanded(
            child: Column(
              children: [
                if (esHoy) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: labColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'HOY',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: labColor,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  nombreDia,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1F2E),
                  ),
                ),
                Text(
                  fecha,
                  style: const TextStyle(
                      fontSize: 12, color: Color(0xFF8892B0)),
                ),
              ],
            ),
          ),
          _NavBtn(
            icon: Icons.chevron_right_rounded,
            onTap: () => context.read<LabBloc>().add(CambiarDia(1)),
          ),
        ],
      ),
    );
  }

  // ── Lista de horarios ───────────────────────────────────────────────────────
  Widget _buildHorarios(List<Horario> horarios) {
    if (horarios.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy_rounded,
                size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text(
              'Sin clases este día',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xFF8892B0),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      itemCount: horarios.length,
      itemBuilder: (context, index) {
        final h = horarios[index];
        return _HorarioItem(
          horario: h,
          labColor: labColor,
          labNombre: labNombre,
          activa: _esClaseActiva(h),
        );
      },
    );
  }

  // ── Error ───────────────────────────────────────────────────────────────────
  Widget _buildError() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off_rounded,
              size: 64, color: Color(0xFF8892B0)),
          SizedBox(height: 16),
          Text('Sin conexión',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1A1F2E))),
          SizedBox(height: 8),
          Text(
            'No hay datos guardados.\nConéctate para cargar los horarios.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Color(0xFF8892B0)),
          ),
        ],
      ),
    );
  }
}

// ─── Botón de navegación ──────────────────────────────────────────────────────
class _NavBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _NavBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: const Color(0xFFF0F2F5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: const Color(0xFF1A1F2E), size: 22),
      ),
    );
  }
}

// ─── Item de horario ──────────────────────────────────────────────────────────
class _HorarioItem extends StatelessWidget {
  final Horario horario;
  final Color labColor;
  final String labNombre;
  final bool activa;

  const _HorarioItem({
    required this.horario,
    required this.labColor,
    required this.labNombre,
    required this.activa,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(
          left: BorderSide(
            color: activa ? labColor : const Color(0xFFE8ECF0),
            width: activa ? 3 : 0.5,
          ),
          top: const BorderSide(color: Color(0xFFE8ECF0), width: 0.5),
          right: const BorderSide(color: Color(0xFFE8ECF0), width: 0.5),
          bottom: const BorderSide(color: Color(0xFFE8ECF0), width: 0.5),
        ),
        boxShadow: activa
            ? [
          BoxShadow(
            color: labColor.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ]
            : [],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            // Hora
            SizedBox(
              width: 52,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    horario.horaInicio.substring(0, 5),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: activa
                          ? labColor
                          : const Color(0xFF1A1F2E),
                    ),
                  ),
                  Text(
                    horario.horaFin.substring(0, 5),
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF8892B0)),
                  ),
                ],
              ),
            ),

            // Divisor vertical
            Container(
              width: 1,
              height: 44,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              color: activa
                  ? labColor.withValues(alpha: 0.3)
                  : const Color(0xFFE8ECF0),
            ),

            // Contenido
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (activa) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: labColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'EN CURSO',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: labColor,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    horario.materia,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1F2E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.person_rounded,
                          size: 11, color: Color(0xFF8892B0)),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          horario.maestro,
                          style: const TextStyle(
                              fontSize: 11, color: Color(0xFF8892B0)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.group_rounded,
                          size: 11, color: Color(0xFF8892B0)),
                      const SizedBox(width: 4),
                      Text(
                        horario.grupoId,
                        style: const TextStyle(
                            fontSize: 11, color: Color(0xFF8892B0)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}