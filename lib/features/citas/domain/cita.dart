enum EstadoCita { programada, completada }

class Cita {
  const Cita({
    required this.id,
    required this.especialidad,
    required this.fechaHora,
    this.nota,
    this.estado = EstadoCita.programada,
    this.creadoEn,
  });
  final String id, especialidad;
  final String? nota;
  final DateTime fechaHora;
  final DateTime? creadoEn;
  final EstadoCita estado;
}
