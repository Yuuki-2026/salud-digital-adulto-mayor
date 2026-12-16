import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salud_digital_epl/features/citas/data/cita_dto.dart';
import 'package:salud_digital_epl/features/citas/data/citas_repository.dart';
import 'package:salud_digital_epl/features/citas/domain/cita.dart';
import 'package:salud_digital_epl/features/citas/presentation/citas_bloc.dart';
import 'package:salud_digital_epl/features/medicamentos/data/medicamento_dto.dart';
import 'package:salud_digital_epl/features/medicamentos/data/medicamentos_repository.dart';
import 'package:salud_digital_epl/features/medicamentos/domain/medicamento.dart';
import 'package:salud_digital_epl/features/medicamentos/presentation/medicamentos_bloc.dart';

class SinAcceso extends CitasMemoria {
  bool falla = true;
  @override
  Stream<List<Cita>> watch() =>
      falla ? Stream.error(StateError('sin acceso')) : super.watch();
}

void main() {
  final fecha = DateTime(2030, 1, 1, 9);
  final cita = Cita(
    id: '',
    especialidad: ' Control ',
    fechaHora: fecha,
    nota: '  ',
  );
  final med = Medicamento(
    id: '',
    nombre: 'Ejemplo',
    dosis: 'Prueba',
    proximaToma: fecha,
    frecuenciaHoras: 12,
  );
  test('Cita DTO convierte fechas, normaliza la nota y protege creadoEn', () {
    final datos = CitaDto.guardar(cita, nuevo: true);
    expect(datos['creadoEn'], isA<FieldValue>());
    expect(datos['nota'], isNull);
    expect(datos['fechaHora'], Timestamp.fromDate(fecha));
    final leida = CitaDto.desde('1', {
      ...datos,
      'creadoEn': Timestamp.fromDate(fecha),
    });
    expect(leida.creadoEn, fecha);
    expect(leida.especialidad, 'Control');
    final actualizacion = CitaDto.guardar(leida, nuevo: false);
    expect(actualizacion.containsKey('creadoEn'), isFalse);
    expect(actualizacion['actualizadoEn'], isA<FieldValue>());
  });
  test(
    'Medicamento DTO conserva la frecuencia y tolera una fecha de alta pendiente',
    () {
      final datos = MedicamentoDto.guardar(med, nuevo: true);
      expect(datos['creadoEn'], isA<FieldValue>());
      final leido = MedicamentoDto.desde('2', {...datos, 'creadoEn': null});
      expect(leido.proximaToma, fecha);
      expect(leido.frecuenciaHoras, 12);
      expect(leido.activo, isTrue);
      expect(
        MedicamentoDto.guardar(leido, nuevo: false).containsKey('creadoEn'),
        isFalse,
      );
    },
  );
  test(
    'CitasBloc permite reintentar una lectura y recibe cambios externos en orden',
    () async {
      final repo = SinAcceso();
      final bloc = CitasBloc(repo);
      addTearDown(() async {
        await bloc.close();
        repo.dispose();
      });
      await bloc.stream.firstWhere((s) => s is CitasError);
      repo.falla = false;
      bloc.add(CargarCitas());
      await bloc.stream.firstWhere((s) => s is CitasCargadas);
      final dos = bloc.stream.firstWhere(
        (s) => s is CitasCargadas && s.lista.length == 2,
      );
      await repo.crear(cita);
      await repo.crear(
        Cita(
          id: '',
          especialidad: 'Antes',
          fechaHora: fecha.subtract(const Duration(hours: 1)),
        ),
      );
      expect(((await dos) as CitasCargadas).lista.first.especialidad, 'Antes');
    },
  );
  test('MedicamentosBloc recibe alta y baja del repositorio', () async {
    final repo = MedicamentosMemoria();
    final bloc = MedicamentosBloc(repo);
    addTearDown(() async {
      await bloc.close();
      repo.dispose();
    });
    await bloc.stream.firstWhere((s) => s is MedicamentosCargados);
    bloc.add(CrearMedicamento(med));
    final datos =
        await bloc.stream.firstWhere(
              (s) =>
                  s is MedicamentosCargados &&
                  s.lista.isNotEmpty &&
                  !s.guardando,
            )
            as MedicamentosCargados;
    bloc.add(EliminarMedicamento(datos.lista.single.id));
    await bloc.stream.firstWhere(
      (s) => s is MedicamentosCargados && s.lista.isEmpty && !s.guardando,
    );
    expect(await repo.listar(), isEmpty);
  });
}
