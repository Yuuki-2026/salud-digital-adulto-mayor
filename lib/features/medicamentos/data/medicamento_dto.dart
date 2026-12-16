import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/medicamento.dart';

class MedicamentoDto {
  static Medicamento desde(String id, Map<String, dynamic> d) => Medicamento(
    id: id,
    nombre: d['nombre'] as String,
    dosis: d['dosis'] as String,
    frecuenciaHoras: d['frecuenciaHoras'] as int,
    activo: d['activo'] as bool,
    proximaToma: (d['proximaToma'] as Timestamp).toDate(),
    creadoEn: (d['creadoEn'] as Timestamp?)?.toDate(),
  );
  static Map<String, dynamic> guardar(
    Medicamento item, {
    required bool nuevo,
  }) => {
    'nombre': item.nombre.trim(),
    'dosis': item.dosis.trim(),
    'frecuenciaHoras': item.frecuenciaHoras,
    'activo': item.activo,
    'proximaToma': Timestamp.fromDate(item.proximaToma),
    if (nuevo) 'creadoEn': FieldValue.serverTimestamp(),
    'actualizadoEn': FieldValue.serverTimestamp(),
  };
}
