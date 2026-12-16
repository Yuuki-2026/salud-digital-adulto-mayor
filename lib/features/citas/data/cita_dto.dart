import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/cita.dart';

class CitaDto {
  static Cita desde(String id, Map<String, dynamic> d) => Cita(
    id: id,
    especialidad: d['especialidad'] as String,
    nota: d['nota'] as String?,
    estado: EstadoCita.values.byName(d['estado'] as String),
    fechaHora: (d['fechaHora'] as Timestamp).toDate(),
    creadoEn: (d['creadoEn'] as Timestamp?)?.toDate(),
  );
  static Map<String, dynamic> guardar(Cita item, {required bool nuevo}) => {
    'especialidad': item.especialidad.trim(),
    'nota': (item.nota ?? '').trim().isEmpty ? null : item.nota!.trim(),
    'estado': item.estado.name,
    'fechaHora': Timestamp.fromDate(item.fechaHora),
    if (nuevo) 'creadoEn': FieldValue.serverTimestamp(),
    'actualizadoEn': FieldValue.serverTimestamp(),
  };
}
