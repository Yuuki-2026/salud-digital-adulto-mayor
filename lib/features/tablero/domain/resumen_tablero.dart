import '../../citas/domain/cita.dart';
import '../../medicamentos/domain/medicamento.dart';

class ResumenTablero {
  const ResumenTablero._(
    this.proximaCita,
    this.proximoMedicamento,
    this.citasPendientes,
    this.medicamentosActivos,
  );
  final Cita? proximaCita;
  final Medicamento? proximoMedicamento;
  final int citasPendientes, medicamentosActivos;

  bool horaPasada(DateTime ahora) =>
      proximoMedicamento?.proximaToma.isBefore(ahora) ?? false;

  /// No modifica las listas ni recalcula horarios de medicamentos.
  factory ResumenTablero.calcular({
    required Iterable<Cita> citas,
    required Iterable<Medicamento> medicamentos,
    DateTime? ahora,
  }) {
    final referencia = ahora ?? DateTime.now();
    Cita? cita;
    Medicamento? medicamento;
    var pendientes = 0, activos = 0;
    for (final c in citas) {
      if (c.estado != EstadoCita.programada ||
          !c.fechaHora.isAfter(referencia)) {
        continue;
      }
      pendientes++;
      if (cita == null || c.fechaHora.isBefore(cita.fechaHora)) {
        cita = c;
      }
    }
    for (final m in medicamentos) {
      if (!m.activo) continue;
      activos++;
      if (medicamento == null ||
          m.proximaToma.isBefore(medicamento.proximaToma)) {
        medicamento = m;
      }
    }
    return ResumenTablero._(cita, medicamento, pendientes, activos);
  }
}
