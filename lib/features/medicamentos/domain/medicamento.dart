class Medicamento {
  const Medicamento({
    required this.id,
    required this.nombre,
    required this.dosis,
    required this.proximaToma,
    required this.frecuenciaHoras,
    this.activo = true,
    this.creadoEn,
  });
  final String id, nombre, dosis;
  final DateTime proximaToma;
  final int frecuenciaHoras;
  final bool activo;
  final DateTime? creadoEn;
}
