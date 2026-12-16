import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:salud_digital_epl/app.dart';
import 'package:salud_digital_epl/core/pages/pagina_error.dart';
import 'package:salud_digital_epl/app_router.dart';
import 'package:salud_digital_epl/features/auth/domain/usuario.dart';
import 'package:salud_digital_epl/features/auth/presentation/sesion_bloc.dart';

GoRouter routerDe(WidgetTester t) =>
    t.widget<MaterialApp>(find.byType(MaterialApp)).routerConfig! as GoRouter;
Future<void> abrir(WidgetTester t) async {
  await t.pumpWidget(const AppSalud());
  await t.pumpAndSettle();
}

Future<void> pulsar(WidgetTester t, String texto) async {
  final boton = find.text(texto);
  await t.ensureVisible(boton);
  await t.pumpAndSettle();
  await t.tap(boton);
  await t.pumpAndSettle();
}

void main() {
  test('La verificación no crea bucles y la sesión abre tablero', () {
    expect(destino(SesionVerificando(), '/'), isNull);
    expect(destino(SesionVerificando(), '/perfil'), '/');
    final sesion = SesionConUsuario(
      const Usuario('id', 'demo@example.org', ''),
    );
    expect(destino(sesion, '/acceso'), '/tablero');
    expect(destino(sesion, '/tablero'), isNull);
    expect(destino(SesionError('fallo'), '/perfil'), '/acceso');
  });
  testWidgets('Arranque sin Firebase informa que la cuenta es temporal', (
    t,
  ) async {
    await abrir(t);
    expect(find.text('Salud Digital Adulto Mayor'), findsOneWidget);
    expect(find.textContaining('Firebase no está configurado'), findsOneWidget);
    expect(find.byType(PaginaError), findsNothing);
  });
  testWidgets('Las cuatro rutas privadas piden sesión', (t) async {
    await abrir(t);
    final r = routerDe(t);
    for (final ruta in ['/tablero', '/citas', '/medicamentos', '/perfil']) {
      r.go(ruta);
      await t.pumpAndSettle();
      expect(r.state.uri.path, '/acceso');
      expect(find.text('Iniciar sesión'), findsOneWidget);
    }
  });
  testWidgets('La ruta desconocida permite volver al acceso', (t) async {
    await abrir(t);
    routerDe(t).go('/desconocida');
    await t.pumpAndSettle();
    expect(find.byType(PaginaError), findsOneWidget);
    expect(find.text('Página no encontrada'), findsOneWidget);
    expect(find.text('No encontramos esta página'), findsOneWidget);
    await pulsar(t, 'Volver al inicio');
    expect(find.text('Iniciar sesión'), findsOneWidget);
  });
  testWidgets('Registro, perfil, salida, error y reingreso sin Firebase', (
    t,
  ) async {
    await abrir(t);
    await pulsar(t, 'Crear una cuenta');
    Future<void> campo(int i, String v) =>
        t.enterText(find.byType(TextFormField).at(i), v);
    const correo = 'ensayo@example.org';
    final clave = List.filled(9, 'a').join();
    await campo(0, correo);
    await campo(1, clave);
    await campo(2, 'x');
    await pulsar(t, 'Crear cuenta');
    expect(find.text('Las contraseñas no coinciden.'), findsOneWidget);
    await campo(2, clave);
    await pulsar(t, 'Crear cuenta');
    expect(find.text('Mi agenda'), findsOneWidget);
    await t.tap(find.byIcon(Icons.person_outline).last);
    await t.pumpAndSettle();
    expect(find.text(correo), findsOneWidget);
    await pulsar(t, 'Cerrar sesión');
    expect(find.text('Iniciar sesión'), findsOneWidget);
    await campo(0, correo);
    await campo(1, '${clave}x');
    await pulsar(t, 'Iniciar sesión');
    expect(find.textContaining('Revisa tus datos'), findsOneWidget);
    await campo(1, clave);
    await pulsar(t, 'Iniciar sesión');
    expect(find.text('Mi agenda'), findsOneWidget);
  });
  testWidgets('Registro a 320 puntos y texto al 200 %', (t) async {
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await abrir(t);
    await pulsar(t, 'Crear una cuenta');
    await pulsar(t, 'Crear cuenta');
    expect(find.text('Escribe tu correo electrónico.'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
