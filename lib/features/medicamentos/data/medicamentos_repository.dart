import '../domain/medicamento.dart';

import '../../../core/data/agenda_repository.dart';
import '../../../core/data/firestore_agenda.dart';
import 'medicamento_dto.dart';

abstract interface class MedicamentosRepository
    implements AgendaRepository<Medicamento> {}

class FirestoreMedicamentosRepository extends FirestoreAgenda<Medicamento>
    implements MedicamentosRepository {
  FirestoreMedicamentosRepository(String uid)
    : super(uid, 'medicamentos', 'proximaToma');
  @override
  Medicamento leer(String id, Datos datos) => MedicamentoDto.desde(id, datos);
  @override
  Datos escribir(Medicamento item, {required bool nuevo}) =>
      MedicamentoDto.guardar(item, nuevo: nuevo);
  @override
  String id(Medicamento item) => item.id;
}

class MedicamentosMemoria extends AgendaMemoria<Medicamento>
    implements MedicamentosRepository {
  MedicamentosMemoria()
    : super(
        (v) => v.id,
        (v, id) => Medicamento(
          id: id,
          proximaToma: v.proximaToma,
          creadoEn: DateTime.now(),
          nombre: v.nombre,
          dosis: v.dosis,
          frecuenciaHoras: v.frecuenciaHoras,
          activo: v.activo,
        ),
        (v) => v.proximaToma,
      );
}
