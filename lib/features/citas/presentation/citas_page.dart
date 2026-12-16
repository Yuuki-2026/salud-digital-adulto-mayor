import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/widgets/editor_agenda.dart';
import '../../../core/widgets/lista_agenda.dart';
import '../domain/cita.dart';
import 'citas_bloc.dart';

class CitasPage extends StatelessWidget {
  const CitasPage({super.key});
  Future<void> abrir(BuildContext context, [Cita? previo]) async {
    final bloc = context.read<CitasBloc>();
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => FormularioCita(previo, (valor) async {
          if (bloc.isClosed) return false;
          final cambio = previo == null
              ? CrearCita(valor)
              : ActualizarCita(valor);
          bloc.add(cambio);
          return cambio.resultado.future;
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final estado = context.watch<CitasBloc>().state;
    if (estado is CitasError) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FalloAgenda(
            'citas',
            () => context.read<CitasBloc>().add(CargarCitas()),
          ),
        ],
      );
    }
    if (estado is! CitasCargadas) {
      return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Cargando citas'),
      );
    }
    return ListaAgenda(
      cita: true,
      cantidad: estado.lista.length,
      guardando: estado.guardando,
      aviso: estado.aviso,
      agregar: () => abrir(context),
      tarjeta: (i) {
        final v = estado.lista[i];
        return FichaAgenda(
          key: ValueKey(v.id),
          nombre: v.especialidad,
          fecha: v.fechaHora,
          tipo: 'cita',
          bloqueado: estado.guardando,
          detalle: v.nota ?? '',
          estado: v.estado == EstadoCita.completada
              ? 'Completada'
              : 'Programada',
          icono: v.estado == EstadoCita.completada
              ? Icons.check_circle_outline
              : Icons.schedule,
          editar: () => abrir(context, v),
          eliminar: () => context.read<CitasBloc>().add(EliminarCita(v.id)),
        );
      },
    );
  }
}

class FormularioCita extends StatelessWidget {
  const FormularioCita(this.previo, this.guardar, {super.key});
  final Future<bool> Function(Cita) guardar;
  final Cita? previo;
  @override
  Widget build(BuildContext context) => EditorAgenda(
    cita: true,
    editar: previo != null,
    nombre: previo?.especialidad ?? '',
    detalle: previo?.nota ?? '',
    fecha: previo?.fechaHora,
    marcado: previo?.estado == EstadoCita.completada,
    frecuencia: 8,
    guardar: (nombre, detalle, fecha, marca, frecuencia) => guardar(
      Cita(
        id: previo?.id ?? '',
        creadoEn: previo?.creadoEn,
        fechaHora: fecha,
        especialidad: nombre,
        nota: detalle.isEmpty ? null : detalle,
        estado: marca ? EstadoCita.completada : EstadoCita.programada,
      ),
    ),
  );
}
