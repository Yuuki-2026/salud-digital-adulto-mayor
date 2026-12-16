import 'package:flutter/material.dart';

import '../../firebase_bootstrap.dart';
import '../widgets/aviso_configuracion.dart';

/// Pantalla temporal para las rutas que todavía no se implementan.
///
/// El kit usa esta página en todas sus rutas. El estudiante la sustituye por
/// las pantallas reales (acceso, tablero, citas, medicamentos y perfil) en los
/// bloques B2–B5 de la guía.
///
/// Muestra siempre el texto «Pendiente de implementar», la ruta y una
/// descripción breve del requisito (R1–R6) que corresponde a la pantalla.
class EnConstruccion extends StatelessWidget {
  const EnConstruccion({
    super.key,
    required this.titulo,
    required this.ruta,
    required this.descripcion,
    required this.resultadoFirebase,
  });

  final String titulo;
  final String ruta;
  final String descripcion;
  final ResultadoFirebase resultadoFirebase;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: Column(
        children: [
          if (!resultadoFirebase.inicializado)
            AvisoConfiguracion(
              mensaje: resultadoFirebase.mensaje,
              detalle: resultadoFirebase.detalle,
            ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.construction_outlined,
                      size: 64,
                      color: tema.colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Pendiente de implementar',
                      textAlign: TextAlign.center,
                      style: tema.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      descripcion,
                      textAlign: TextAlign.center,
                      style: tema.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 20),
                    Semantics(
                      label: 'Ruta actual: $ruta',
                      child: Chip(
                        avatar: const Icon(Icons.route_outlined, size: 20),
                        label: Text('Ruta: $ruta'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Pantalla del kit de arranque. Sustitúyela por la '
                      'pantalla real según la guía de la EPL.',
                      textAlign: TextAlign.center,
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
