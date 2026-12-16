import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/fechas.dart';
import '../../../core/widgets/lista_agenda.dart';
import '../../citas/presentation/citas_bloc.dart';
import '../../medicamentos/presentation/medicamentos_bloc.dart';
import '../domain/resumen_tablero.dart';

class TableroPage extends StatefulWidget {
  const TableroPage({super.key});
  @override
  State<TableroPage> createState() => _TableroPageState();
}

class _TableroPageState extends State<TableroPage> {
  Timer? _reloj;
  @override
  void initState() {
    super.initState();
    _reloj = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _reloj?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CitasBloc>().state;
    final m = context.watch<MedicamentosBloc>().state;
    final tema = Theme.of(context);
    final ahora = DateTime.now();
    final r = ResumenTablero.calcular(
      ahora: ahora,
      citas: c is CitasCargadas ? c.lista : [],
      medicamentos: m is MedicamentosCargados ? m.lista : [],
    );
    final cita = r.proximaCita, med = r.proximoMedicamento;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
      children: [
        Text('Mi agenda', style: tema.textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text('Hoy, ${formatearFechaCorta(ahora)}'),
        const SizedBox(height: 20),
        if (c is CitasError)
          FalloAgenda(
            'citas',
            () => context.read<CitasBloc>().add(CargarCitas()),
          )
        else if (c is CitasCargadas)
          _Resumen(
            titulo: 'Próxima cita',
            icono: Icons.calendar_month_outlined,
            nombre: cita?.especialidad ?? 'Sin citas próximas',
            fecha: cita?.fechaHora,
            detalle: 'Citas pendientes · ${r.citasPendientes}',
            accion: 'Ver citas',
            ruta: '/citas',
          )
        else
          const LinearProgressIndicator(semanticsLabel: 'Cargando citas'),
        const SizedBox(height: 18),
        if (m is MedicamentosError)
          FalloAgenda(
            'medicamentos',
            () => context.read<MedicamentosBloc>().add(CargarMedicamentos()),
          )
        else if (m is MedicamentosCargados)
          _Resumen(
            titulo: r.horaPasada(ahora)
                ? 'Medicamento · hora registrada ya pasada'
                : 'Próximo medicamento',
            icono: Icons.medication_outlined,
            nombre: med?.nombre ?? 'Sin medicamentos activos',
            fecha: med?.proximaToma,
            detalle: 'Medicamentos activos · ${r.medicamentosActivos}',
            accion: 'Ver medicamentos',
            ruta: '/medicamentos',
          )
        else
          const LinearProgressIndicator(
            semanticsLabel: 'Cargando medicamentos',
          ),
      ],
    );
  }
}

class _Resumen extends StatelessWidget {
  const _Resumen({
    required this.titulo,
    required this.icono,
    required this.nombre,
    required this.fecha,
    required this.detalle,
    required this.accion,
    required this.ruta,
  });
  final String titulo, nombre, detalle, accion, ruta;
  final DateTime? fecha;
  final IconData icono;
  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final color = tema.colorScheme;
    final cita = ruta == '/citas';
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: cita ? color.primaryContainer : color.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: DefaultTextStyle(
          style: tema.textTheme.bodyLarge!.copyWith(
            color: cita ? color.onPrimaryContainer : color.onTertiaryContainer,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    icono,
                    color: cita
                        ? color.onPrimaryContainer
                        : color.onTertiaryContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Semantics(header: true, child: Text(titulo))),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                nombre,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 23,
                ),
              ),
              if (fecha != null) Text(formatearFechaHora(fecha!)),
              const SizedBox(height: 8),
              Text(detalle),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go(ruta),
                child: Text(accion, textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
