import 'package:flutter/material.dart';

import 'app.dart';
import 'firebase_bootstrap.dart';

/// Punto de entrada de «Salud Digital».
///
/// La inicialización de Firebase es tolerante a fallos: si el proyecto no está
/// configurado (por ejemplo, en modo contingencia sin `google-services.json`),
/// la app arranca igual y recibe el estado en [ResultadoFirebase].
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final resultadoFirebase = const bool.fromEnvironment('DEMO')
      ? const ResultadoFirebase(
          inicializado: false,
          mensaje: 'Modo de práctica local.',
        )
      : await inicializarFirebase();
  debugPrint(resultadoFirebase.mensaje);
  if (!resultadoFirebase.inicializado && resultadoFirebase.detalle != null) {
    debugPrint('Detalle de Firebase: ${resultadoFirebase.detalle}');
  }

  runApp(AppSalud(resultadoFirebase: resultadoFirebase));
}
