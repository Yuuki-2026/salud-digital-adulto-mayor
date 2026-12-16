import 'package:flutter/material.dart';
import '../utils/fechas.dart';

class EditorAgenda extends StatefulWidget {
  const EditorAgenda({
    super.key,
    required this.cita,
    required this.editar,
    required this.nombre,
    required this.detalle,
    required this.fecha,
    required this.marcado,
    required this.frecuencia,
    required this.guardar,
  });
  final bool cita, editar, marcado;
  final String nombre, detalle;
  final DateTime? fecha;
  final int frecuencia;
  final Future<bool> Function(String, String, DateTime, bool, int) guardar;
  @override
  State<EditorAgenda> createState() => _EditorAgendaState();
}

class _EditorAgendaState extends State<EditorAgenda> {
  final _form = GlobalKey<FormState>();
  late final nombre = TextEditingController(text: widget.nombre);
  late final detalle = TextEditingController(text: widget.detalle);
  late DateTime? dia = widget.fecha;
  late TimeOfDay? hora = widget.fecha == null
      ? null
      : TimeOfDay.fromDateTime(widget.fecha!);
  late bool marca = widget.marcado;
  late int frecuencia = widget.frecuencia;
  bool faltaFecha = false, guardando = false, fallo = false;
  final focos = List.generate(4, (_) => FocusNode());
  @override
  void dispose() {
    for (final foco in focos) {
      foco.dispose();
    }
    nombre.dispose();
    detalle.dispose();
    super.dispose();
  }

  Future<void> elegirDia() async {
    final d = await showDatePicker(
      context: context,
      initialDate: dia ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
      helpText: 'Elige el día',
    );
    if (mounted && d != null) setState(() => dia = d);
  }

  Future<void> elegirHora() async {
    final t = await showTimePicker(
      context: context,
      initialTime: hora ?? TimeOfDay.now(),
      helpText: 'Elige la hora',
    );
    if (mounted && t != null) setState(() => hora = t);
  }

  Future<void> enviar() async {
    if (guardando) return;
    final valido = _form.currentState!.validate();
    setState(() => faltaFecha = dia == null || hora == null);
    if (!valido || faltaFecha) {
      final foco =
          focos[nombre.text.trim().isEmpty
              ? 0
              : !valido
              ? 1
              : dia == null
              ? 2
              : 3];
      foco.requestFocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && foco.context != null) {
          Scrollable.ensureVisible(foco.context!, alignment: 0.25);
        }
      });
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      guardando = true;
      fallo = false;
    });
    final d = dia!, h = hora!;
    final ok = await widget.guardar(
      nombre.text.trim(),
      detalle.text.trim(),
      DateTime(d.year, d.month, d.day, h.hour, h.minute),
      marca,
      frecuencia,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      guardando = false;
      fallo = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cita = widget.cita;
    final titulo = widget.editar
        ? (cita ? 'Editar cita' : 'Editar medicamento')
        : (cita ? 'Nueva cita' : 'Nuevo medicamento');
    final tema = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: AbsorbPointer(
            absorbing: guardando,
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Cancelar'),
                    ),
                  ),
                  Text(titulo, style: tema.textTheme.headlineSmall),
                  const SizedBox(height: 20),
                  TextFormField(
                    focusNode: focos[0],
                    controller: nombre,
                    maxLength: 80,
                    decoration: InputDecoration(
                      labelText: cita ? 'Especialidad' : 'Nombre',
                      errorMaxLines: 4,
                    ),
                    validator: (v) => (v ?? '').trim().isEmpty
                        ? (cita
                              ? 'Escribe la especialidad.'
                              : 'Escribe el nombre.')
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    focusNode: focos[1],
                    controller: detalle,
                    maxLength: cita ? null : 40,
                    maxLines: cita ? 3 : 1,
                    decoration: InputDecoration(
                      labelText: cita ? 'Nota opcional' : 'Dosis',
                      errorMaxLines: 3,
                      alignLabelWithHint: true,
                    ),
                    validator: (v) => !cita && (v ?? '').trim().isEmpty
                        ? 'Escribe la dosis indicada.'
                        : null,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    cita ? 'Fecha de la cita' : 'Próxima toma',
                    style: tema.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    focusNode: focos[2],
                    onPressed: elegirDia,
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(
                      dia == null ? 'Elegir fecha' : formatearFechaCorta(dia!),
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    focusNode: focos[3],
                    onPressed: elegirHora,
                    icon: const Icon(Icons.schedule),
                    label: Text(
                      hora == null
                          ? 'Elegir hora'
                          : formatearHora(hora!.hour, hora!.minute),
                    ),
                  ),
                  if (faltaFecha && (dia == null || hora == null))
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        'Elige la fecha y la hora.',
                        style: TextStyle(color: tema.colorScheme.error),
                      ),
                    ),
                  if (!cita) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Frecuencia en horas',
                      style: tema.textTheme.titleMedium,
                    ),
                    Wrap(
                      spacing: 12,
                      children: [
                        for (final f in [8, 12, 24])
                          ChoiceChip(
                            label: Text('$f h'),
                            selected: frecuencia == f,
                            onSelected: (_) => setState(() => frecuencia = f),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      cita ? 'Cita completada' : 'Medicamento activo',
                    ),
                    value: marca,
                    onChanged: (v) => setState(() => marca = v),
                  ),
                  const SizedBox(height: 18),
                  if (fallo)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        'No se pudo guardar. Conservamos tus datos en este formulario. Vuelve a intentarlo.',
                        style: TextStyle(color: tema.colorScheme.error),
                      ),
                    ),
                  FilledButton(
                    onPressed: guardando ? null : enviar,
                    child: Text(
                      guardando
                          ? 'Guardando…'
                          : widget.editar
                          ? 'Guardar cambios'
                          : cita
                          ? 'Guardar cita'
                          : 'Guardar medicamento',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
