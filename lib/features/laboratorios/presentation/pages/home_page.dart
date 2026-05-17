import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection_container.dart';
import '../bloc/lab_bloc.dart';
import '../bloc/lab_event.dart';
import '../bloc/lab_state.dart';
import '../../domain/entities/horario.dart';
import 'detalle_lab_page.dart';

const _labsConfig = [
  {
    'id': 1,
    'nombre': 'Laboratorio 1',
    'color': Color(0xFF1976D2),
    'bg': Color(0xFFE3F2FD),
  },
  {
    'id': 2,
    'nombre': 'Laboratorio 2',
    'color': Color(0xFF00897B),
    'bg': Color(0xFFE0F2F1),
  },
  {
    'id': 3,
    'nombre': 'Laboratorio 3',
    'color': Color(0xFF8E24AA),
    'bg': Color(0xFFF3E5F5),
  },
  {
    'id': 4,
    'nombre': 'Laboratorio 4',
    'color': Color(0xFF3949AB),
    'bg': Color(0xFFE8EAF6),
  },
];

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LabBloc>()..add(LoadAllHorarios()),
      child: const _HomeView(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: BlocBuilder<LabBloc, LabState>(
        builder: (context, state) {
          Map<int, List<Horario>> horariosPorLab = {};
          if (state is LabAllLoaded) {
            horariosPorLab = state.horariosPorLab;
          }

          return Column(
            children: [
              _Header(
                onRefresh: () =>
                    context.read<LabBloc>().add(LoadAllHorarios()),
              ),
              Expanded(
                child: state is LabLoading
                    ? const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF1A3A6B),
                  ),
                )
                    : state is LabError
                    ? Center(child: Text(state.message))
                    : _Grid(horariosPorLab: horariosPorLab),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                child: const Text(
                  '© 2026 Instituto Tecnológico Superior de Huauchinango',
                  style: TextStyle(fontSize: 10, color: Color(0xFF8892B0)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─── Header ──────────────────────────────────────────────────────────────────
class _Header extends StatelessWidget {
  final VoidCallback onRefresh;
  const _Header({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dias = ['Domingo', 'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado'];
    final meses = ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'];

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D1B3E), Color(0xFF1A3A6B)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/logo_tec.png',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.school_rounded,
                          color: Color(0xFF1A3A6B),
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CENTRO DE CÓMPUTO',
                        style: TextStyle(fontSize: 10, color: Color(0xFF8892B0), letterSpacing: 1.5),
                      ),
                      Text(
                        'ITSH',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF4DA3FF)),
                      ),
                    ],
                  ),
                ],
              ),
              GestureDetector(
                onTap: onRefresh,
                child: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E3A5F),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.refresh_rounded,
                    color: Color(0xFF8892B0),
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('¡Bienvenido! ', style: TextStyle(fontSize: 13, color: Color(0xFF8892B0))),
                        Text('👋', style: TextStyle(fontSize: 14)),
                      ],
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Selecciona un\nLaboratorio',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white, height: 1.2),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  children: [
                    _CounterIcon(),
                    SizedBox(height: 6),
                    Text('Disponibles', style: TextStyle(fontSize: 10, color: Color(0xFF8892B0))),
                    Text('4 de 4', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A3A6B))),
                    Text('Laboratorios', style: TextStyle(fontSize: 10, color: Color(0xFF8892B0))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFF1E3A5F),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6, height: 6,
                  decoration: const BoxDecoration(color: Color(0xFF4CAF50), shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Text(
                  'Hoy, ${dias[now.weekday % 7]} ${now.day} de ${meses[now.month - 1]}',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF8892B0)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CounterIcon extends StatelessWidget {
  const _CounterIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44, height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFF4DA3FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.desktop_mac_rounded, color: Colors.white, size: 24),
    );
  }
}

// ─── Grid ─────────────────────────────────────────────────────────────────────
class _Grid extends StatelessWidget {
  final Map<int, List<Horario>> horariosPorLab;
  const _Grid({required this.horariosPorLab});

  // Retorna el horario únicamente si coincide EXACTAMENTE con la hora actual (Clase activa)
  Horario? _claseActualOcupada(List<Horario>? horarios) {
    if (horarios == null || horarios.isEmpty) return null;
    final now = DateTime.now();
    final dias = ['Domingo', 'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado'];
    final diaHoy = dias[now.weekday % 7];
    final hoy = horarios.where((h) => h.diaSemana == diaHoy).toList();

    if (hoy.isEmpty) return null;
    final minutos = now.hour * 60 + now.minute;

    for (final h in hoy) {
      final ini = _toMin(h.horaInicio);
      final fin = _toMin(h.horaFin);
      if (minutos >= ini && minutos < fin) return h;
    }
    return null;
  }

  int _toMin(String hora) {
    final p = hora.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.78,
      ),
      itemCount: _labsConfig.length,
      itemBuilder: (context, index) {
        final lab = _labsConfig[index];
        final id = lab['id'] as int;
        final horario = _claseActualOcupada(horariosPorLab[id]);
        return _LabCard(
          id: id,
          nombre: lab['nombre'] as String,
          color: lab['color'] as Color,
          bgColor: lab['bg'] as Color,
          horarioActual: horario,
        );
      },
    );
  }
}

// ─── Card con Animación Flip 3D + Brillo Pulsante + Estado Dinámico ──────────
class _LabCard extends StatefulWidget {
  final int id;
  final String nombre;
  final Color color;
  final Color bgColor;
  final Horario? horarioActual;

  const _LabCard({
    required this.id,
    required this.nombre,
    required this.color,
    required this.bgColor,
    this.horarioActual,
  });

  @override
  State<_LabCard> createState() => _LabCardState();
}

class _LabCardState extends State<_LabCard> with TickerProviderStateMixin {
  late AnimationController _animCtrl;
  late AnimationController _pulseCtrl; // Controlador para el brillo de la flecha
  late Animation<double> _pulseAnim;
  bool _mostrarDorso = false;

  @override
  void initState() {
    super.initState();
    // 1. Animación de Giro 3D
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _animCtrl.addListener(() {
      if (_animCtrl.value >= 0.5 && !_mostrarDorso) {
        setState(() => _mostrarDorso = true);
      } else if (_animCtrl.value < 0.5 && _mostrarDorso) {
        setState(() => _mostrarDorso = false);
      }
    });

    // 2. Animación de Pulso/Brillo para la flecha
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true); // Hace que vaya y venga de forma infinita

    _pulseAnim = Tween<double>(begin: 3.0, end: 10.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _ejecutarGiro() {
    if (_animCtrl.isCompleted) {
      _animCtrl.reverse();
    } else {
      _animCtrl.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tieneInfo = widget.horarioActual != null;

    return AnimatedBuilder(
      animation: _animCtrl,
      builder: (context, child) {
        final angulo = _animCtrl.value * pi;
        return Transform(
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.002)
            ..rotateY(angulo),
          alignment: Alignment.center,
          child: _mostrarDorso
              ? Transform(
            transform: Matrix4.identity()..rotateY(pi),
            alignment: Alignment.center,
            child: _buildCaraTrasera(tieneInfo),
          )
              : _buildCaraFrontal(tieneInfo),
        );
      },
    );
  }

  // ── CARA FRONTAL (Ocupado/Disponible dinámico e icono central) ──────────────
  Widget _buildCaraFrontal(bool estaOcupado) {
    // Definimos colores dinámicos según el estado del laboratorio
    final colorEstado = estaOcupado ? const Color(0xFFFF3B30) : const Color(0xFF4CAF50);
    final textoEstado = estaOcupado ? 'Ocupado' : 'Disponible';

    return GestureDetector(
      onTap: _ejecutarGiro,
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Indicador Superior Dinámico (Verde disponible / Rojo ocupado)
            Align(
              alignment: Alignment.topRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6, height: 6,
                    decoration: BoxDecoration(color: colorEstado, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    textoEstado,
                    style: TextStyle(fontSize: 11, color: colorEstado, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            // Icono Central de Laptop
            Expanded(
              child: Center(
                child: Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(
                    color: widget.bgColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.laptop_mac_rounded, color: widget.color, size: 36),
                ),
              ),
            ),
            // Nombre inferior + Flecha con Brillo Pulsante Animado
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.nombre,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A1F2E)),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetalleLab(
                          labId: widget.id,
                          labNombre: widget.nombre,
                          labColor: widget.color,
                        ),
                      ),
                    );
                  },
                  child: AnimatedBuilder(
                    animation: _pulseAnim,
                    builder: (context, child) {
                      return Container(
                        width: 28, height: 28,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0F2F5),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: widget.color.withOpacity(estaOcupado ? 0.3 : 0.15),
                              blurRadius: _pulseAnim.value, // El radio cambia dinámicamente simulando un brillo
                              spreadRadius: _pulseAnim.value / 4,
                            )
                          ],
                        ),
                        child: Icon(Icons.arrow_forward_rounded, size: 14, color: widget.color),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── CARA TRASERA (Muestra los datos de la Clase Completa) ──────────────────
  Widget _buildCaraTrasera(bool tieneInfo) {
    return GestureDetector(
      onTap: _ejecutarGiro,
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: widget.color.withOpacity(0.25),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.nombre,
              style: const TextStyle(fontSize: 12, color: Colors.white70, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: tieneInfo
                  ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'MATERIA:',
                    style: TextStyle(fontSize: 8, color: Colors.white60, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    widget.horarioActual!.materia,
                    style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'DOCENTE:',
                    style: TextStyle(fontSize: 8, color: Colors.white60, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    widget.horarioActual!.maestro,
                    style: const TextStyle(fontSize: 10, color: Colors.white),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('GRUPO:', style: TextStyle(fontSize: 8, color: Colors.white60, fontWeight: FontWeight.bold)),
                          Text(widget.horarioActual!.grupoId, style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('HORARIO:', style: TextStyle(fontSize: 8, color: Colors.white60, fontWeight: FontWeight.bold)),
                          Text('${widget.horarioActual!.horaInicio.substring(0,5)}-${widget.horarioActual!.horaFin.substring(0,5)}', style: const TextStyle(fontSize: 9, color: Colors.white)),
                        ],
                      ),
                    ],
                  ),
                ],
              )
                  : const Center(
                child: Text(
                  'Sin clases en este momento',
                  style: TextStyle(fontSize: 11, color: Colors.white70, fontStyle: FontStyle.italic),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}