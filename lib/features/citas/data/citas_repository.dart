import '../domain/cita.dart';

import '../../../core/data/agenda_repository.dart';
import '../../../core/data/firestore_agenda.dart';
import 'cita_dto.dart';

abstract interface class CitasRepository implements AgendaRepository<Cita> {}

class FirestoreCitasRepository extends FirestoreAgenda<Cita>
    implements CitasRepository {
  FirestoreCitasRepository(String uid) : super(uid, 'citas', 'fechaHora');
  @override
  Cita leer(String id, Datos datos) => CitaDto.desde(id, datos);
  @override
  Datos escribir(Cita item, {required bool nuevo}) =>
      CitaDto.guardar(item, nuevo: nuevo);
  @override
  String id(Cita item) => item.id;
}

class CitasMemoria extends AgendaMemoria<Cita> implements CitasRepository {
  CitasMemoria()
    : super(
        (v) => v.id,
        (v, id) => Cita(
          id: id,
          fechaHora: v.fechaHora,
          creadoEn: DateTime.now(),
          especialidad: v.especialidad,
          nota: v.nota,
          estado: v.estado,
        ),
        (v) => v.fechaHora,
      );
}
