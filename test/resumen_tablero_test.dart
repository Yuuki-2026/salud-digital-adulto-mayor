import 'package:flutter_test/flutter_test.dart';
import 'package:salud_digital_epl/features/citas/domain/cita.dart';
import 'package:salud_digital_epl/features/medicamentos/domain/medicamento.dart';
import 'package:salud_digital_epl/features/tablero/domain/resumen_tablero.dart';

void main() {
  final ahora = DateTime(2026, 12, 15, 9);
  Cita cita(int hora, {EstadoCita estado = EstadoCita.programada}) => Cita(
    id: 'c$hora',
    especialidad: 'Control',
    fechaHora: DateTime(2026, 12, 15, hora),
    estado: estado,
  );
  Medicamento med(int hora, {bool activo = true}) => Medicamento(
    id: 'm$hora',
    nombre: 'Ejemplo',
    dosis: 'Prueba',
    proximaToma: DateTime(2026, 12, 15, hora),
    frecuenciaHoras: 12,
    activo: activo,
  );
  test('Horario registrado pasado, actual y futuro', () {
    for (final h in [8, 9, 10]) {
      final r = ResumenTablero.calcular(
        citas: [],
        medicamentos: [med(12), med(h)],
        ahora: ahora,
      );
      expect(r.horaPasada(ahora), h < 9);
      expect(r.proximoMedicamento?.id, 'm$h');
    }
  });
  test(
    'Excluye citas pasadas o completadas y medicamentos inactivos sin reordenar las listas',
    () {
      final citas = [
        cita(15),
        cita(8),
        cita(10, estado: EstadoCita.completada),
        cita(12),
      ];
      final r = ResumenTablero.calcular(
        ahora: ahora,
        citas: citas,
        medicamentos: [med(17), med(10, activo: false), med(14)],
      );
      expect(r.proximaCita?.id, 'c12');
      expect(r.proximoMedicamento?.id, 'm14');
      expect(r.citasPendientes, 2);
      expect(r.medicamentosActivos, 2);
      expect(citas.first.id, 'c15');
    },
  );
  test('Distingue una agenda sin próximas actividades', () {
    final r = ResumenTablero.calcular(
      ahora: ahora,
      citas: [cita(7)],
      medicamentos: [med(15, activo: false)],
    );
    expect(r.proximaCita, isNull);
    expect(r.proximoMedicamento, isNull);
  });
}
