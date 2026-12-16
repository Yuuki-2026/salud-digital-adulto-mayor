import 'package:flutter/material.dart';
import '../utils/fechas.dart';

class FalloAgenda extends StatelessWidget {
  const FalloAgenda(this.grupo, this.reintentar, {super.key});
  final String grupo;
  final VoidCallback reintentar;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'No pudimos cargar tus $grupo. Revisa la conexión y los permisos de tu cuenta.',
        ),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: reintentar, child: const Text('Reintentar')),
      ],
    ),
  );
}

class ListaAgenda extends StatelessWidget {
  const ListaAgenda({
    super.key,
    required this.cita,
    required this.cantidad,
    required this.tarjeta,
    required this.agregar,
    required this.guardando,
    this.aviso,
  });
  final bool cita, guardando;
  final int cantidad;
  final String? aviso;
  final Widget Function(int) tarjeta;
  final VoidCallback agregar;
  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: cantidad + 1,
      itemBuilder: (_, i) {
        if (i > 0) return tarjeta(i - 1);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              onPressed: guardando ? null : agregar,
              icon: const Icon(Icons.add),
              label: Text(
                cita ? 'Nueva cita' : 'Nuevo medicamento',
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            if (guardando)
              const LinearProgressIndicator(
                semanticsLabel: 'Guardando cambios',
              ),
            if (aviso != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  aviso!,
                  style: TextStyle(color: tema.colorScheme.error),
                ),
              ),
            if (cantidad == 0) ...[
              const SizedBox(height: 44),
              Icon(
                cita
                    ? Icons.event_available_outlined
                    : Icons.medication_outlined,
                size: 60,
                color: tema.colorScheme.primary,
              ),
              const SizedBox(height: 20),
              Text(
                cita ? 'Aún no tienes citas' : 'Aún no tienes medicamentos',
                style: tema.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                cita
                    ? 'Agrega una cita para ver aquí la fecha y la especialidad.'
                    : 'Agrega un medicamento para consultar su horario.',
                textAlign: TextAlign.center,
              ),
            ],
          ],
        );
      },
    );
  }
}

class FichaAgenda extends StatelessWidget {
  const FichaAgenda({
    super.key,
    required this.nombre,
    required this.fecha,
    required this.detalle,
    required this.estado,
    required this.icono,
    required this.tipo,
    required this.editar,
    required this.eliminar,
    required this.bloqueado,
  });
  final String nombre, detalle, estado, tipo;
  final DateTime fecha;
  final IconData icono;
  final VoidCallback editar, eliminar;
  final bool bloqueado;
  Future<void> confirmar(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text('¿Eliminar $tipo?'),
        content: Text(
          'Se quitará «$nombre» del ${formatearFechaHora(fecha)} de tu agenda. Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (context.mounted && ok == true) eliminar();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: tema.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(nombre, style: tema.textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(formatearFechaHora(fecha)),
            if (detalle.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(detalle),
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(icono, color: tema.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(estado)),
              ],
            ),
            const Divider(height: 24),
            Wrap(
              spacing: 8,
              children: [
                Tooltip(
                  excludeFromSemantics: true,
                  message: 'Editar $tipo',
                  child: TextButton.icon(
                    onPressed: bloqueado ? null : editar,
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(
                      'Editar',
                      semanticsLabel:
                          'Editar $tipo $nombre, ${formatearFechaHora(fecha)}',
                    ),
                  ),
                ),
                Tooltip(
                  excludeFromSemantics: true,
                  message: 'Eliminar $tipo',
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: tema.colorScheme.error,
                    ),
                    onPressed: bloqueado ? null : () => confirmar(context),
                    icon: const Icon(Icons.delete_outline),
                    label: Text(
                      'Eliminar',
                      semanticsLabel:
                          'Eliminar $tipo $nombre, ${formatearFechaHora(fecha)}',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
