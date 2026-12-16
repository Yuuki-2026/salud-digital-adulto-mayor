// Evidencias opcionales de widgets con datos ficticios y las fuentes del SDK.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salud_digital_epl/app.dart';

void main() {
  const fuentes = String.fromEnvironment('FUENTES');
  if (fuentes.isEmpty) return;
  testWidgets('Capturas de la agenda de práctica', (t) async {
    await t.runAsync(() async {
      Future<ByteData> leer(String archivo) async =>
          ByteData.sublistView(await File('$fuentes/$archivo').readAsBytes());
      await (FontLoader('Roboto')
            ..addFont(leer('roboto-regular.ttf'))
            ..addFont(leer('roboto-bold.ttf')))
          .load();
      await (FontLoader(
        'MaterialIcons',
      )..addFont(leer('materialicons-regular.otf'))).load();
    });
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(412, 915);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(key: key, child: const AppSalud()));
    await t.pumpAndSettle();
    Future<void> foto(String nombre) async {
      await t.pumpAndSettle();
      final capa =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await t.runAsync(() async {
        final imagen = await capa.toImage(pixelRatio: 1.5);
        final datos = await imagen.toByteData(format: ui.ImageByteFormat.png);
        await File(
          'docs/evidencias/$nombre.png',
        ).writeAsBytes(datos!.buffer.asUint8List());
        imagen.dispose();
      });
    }

    Future<void> tap(Finder f) async {
      await t.pumpAndSettle();
      await Scrollable.ensureVisible(t.element(f), alignment: 0.5);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    Future<void> boton(String s) => tap(find.text(s).last);
    Future<void> campo(int i, String texto) =>
        t.enterText(find.byType(TextFormField).at(i), texto);
    await foto('01_acceso');
    await boton('Crear una cuenta');
    final clave = List.filled(10, 'x').join();
    await campo(0, 'demo@example.org');
    await campo(1, clave);
    await campo(2, clave);
    await boton('Crear cuenta');
    for (final cita in [true, false]) {
      await tap(
        find
            .byIcon(cita ? Icons.event_outlined : Icons.medication_outlined)
            .last,
      );
      await boton(cita ? 'Nueva cita' : 'Nuevo medicamento');
      await campo(0, cita ? 'Control de rutina' : 'Ejemplo A');
      await campo(1, cita ? 'Llevar el documento de prueba' : 'Dosis ficticia');
      await boton('Elegir fecha');
      Navigator.of(
        t.element(find.byType(DatePickerDialog)),
      ).pop(DateTime.now().add(Duration(days: cita ? 3 : 1)));
      await t.pumpAndSettle();
      await boton('Elegir hora');
      Navigator.of(
        t.element(find.byType(TimePickerDialog)),
      ).pop(TimeOfDay(hour: cita ? 10 : 8, minute: cita ? 30 : 0));
      await t.pumpAndSettle();
      if (!cita) await boton('12 h');
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pumpAndSettle();
      await t.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, 750),
      );
      await foto(cita ? '02_formulario' : '04_medicamento');
      await boton(cita ? 'Guardar cita' : 'Guardar medicamento');
      await foto(cita ? '03_citas' : '05_lista');
    }
    await tap(find.byIcon(Icons.home_outlined).last);
    await foto('06_tablero');
    t.platformDispatcher.textScaleFactorTestValue = 2;
    await t.pumpAndSettle();
    await foto('07_texto_200');
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpAndSettle();
  });
}
