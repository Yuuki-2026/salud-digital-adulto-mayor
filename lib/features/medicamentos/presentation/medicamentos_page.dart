import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/widgets/editor_agenda.dart';
import '../../../core/widgets/lista_agenda.dart';
import '../domain/medicamento.dart';
import 'medicamentos_bloc.dart';

class MedicamentosPage extends StatelessWidget {
  const MedicamentosPage({super.key});
  Future<void> abrir(BuildContext context, [Medicamento? previo]) async {
    final bloc = context.read<MedicamentosBloc>();
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => FormularioMedicamento(previo, (valor) async {
          if (bloc.isClosed) return false;
          final cambio = previo == null
              ? CrearMedicamento(valor)
              : ActualizarMedicamento(valor);
          bloc.add(cambio);
          return cambio.resultado.future;
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final estado = context.watch<MedicamentosBloc>().state;
    if (estado is MedicamentosError) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FalloAgenda(
            'medicamentos',
            () => context.read<MedicamentosBloc>().add(CargarMedicamentos()),
          ),
        ],
      );
    }
    if (estado is! MedicamentosCargados) {
      return const Center(
        child: CircularProgressIndicator(
          semanticsLabel: 'Cargando medicamentos',
        ),
      );
    }
    return ListaAgenda(
      cita: false,
      cantidad: estado.lista.length,
      guardando: estado.guardando,
      aviso: estado.aviso,
      agregar: () => abrir(context),
      tarjeta: (i) {
        final v = estado.lista[i];
        return FichaAgenda(
          key: ValueKey(v.id),
          nombre: v.nombre,
          fecha: v.proximaToma,
          tipo: 'medicamento',
          bloqueado: estado.guardando,
          detalle: '${v.dosis} · Cada ${v.frecuenciaHoras} horas',
          estado: v.activo ? 'Activo' : 'Inactivo',
          icono: v.activo
              ? Icons.check_circle_outline
              : Icons.pause_circle_outline,
          editar: () => abrir(context, v),
          eliminar: () =>
              context.read<MedicamentosBloc>().add(EliminarMedicamento(v.id)),
        );
      },
    );
  }
}

class FormularioMedicamento extends StatelessWidget {
  const FormularioMedicamento(this.previo, this.guardar, {super.key});
  final Future<bool> Function(Medicamento) guardar;
  final Medicamento? previo;
  @override
  Widget build(BuildContext context) => EditorAgenda(
    cita: false,
    editar: previo != null,
    nombre: previo?.nombre ?? '',
    detalle: previo?.dosis ?? '',
    fecha: previo?.proximaToma,
    marcado: previo?.activo ?? true,
    frecuencia: previo?.frecuenciaHoras ?? 8,
    guardar: (nombre, detalle, fecha, marca, frecuencia) => guardar(
      Medicamento(
        id: previo?.id ?? '',
        creadoEn: previo?.creadoEn,
        proximaToma: fecha,
        nombre: nombre,
        dosis: detalle,
        activo: marca,
        frecuenciaHoras: frecuencia,
      ),
    ),
  );
}
