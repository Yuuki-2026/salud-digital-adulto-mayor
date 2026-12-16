import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salud_digital_epl/app.dart';

void main() {
  for (final escala in [1.0, 2.0]) {
    testWidgets(
      'Agenda completa a ${escala * 100}% y aislamiento entre cuentas',
      (t) async {
        t.view.physicalSize = Size(escala == 1 ? 390 : 320, 760);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        t.platformDispatcher.textScaleFactorTestValue = escala;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await t.pumpWidget(const AppSalud());
        await t.pumpAndSettle();
        Future<void> controles() async {
          await expectLater(t, meetsGuideline(androidTapTargetGuideline));
          await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
        }

        Future<void> tap(Finder f) async {
          await t.pumpAndSettle();
          await Scrollable.ensureVisible(t.element(f), alignment: 0.5);
          await t.pumpAndSettle();
          await t.tap(f);
          await t.pumpAndSettle();
        }

        Future<void> boton(String s) => tap(find.text(s).last);
        Future<void> ir(IconData icono) => tap(find.byIcon(icono).last);
        Future<void> campo(int i, String v) =>
            t.enterText(find.byType(TextFormField).at(i), v);
        final clave = List.filled(9, 'x').join();
        Future<void> cuenta(String id) async {
          await boton('Crear una cuenta');
          await campo(0, '$id@example.org');
          await campo(1, clave);
          await campo(2, clave);
          await boton('Crear cuenta');
          expect(find.text('Mi agenda'), findsOneWidget);
        }

        Future<void> fecha() async {
          await boton('Elegir fecha');
          Navigator.of(
            t.element(find.byType(DatePickerDialog)),
          ).pop(DateTime.now().add(const Duration(days: 2)));
          await t.pumpAndSettle();
          await boton('Elegir hora');
          Navigator.of(
            t.element(find.byType(TimePickerDialog)),
          ).pop(const TimeOfDay(hour: 9, minute: 15));
          await t.pumpAndSettle();
        }

        await cuenta('uno');
        await controles();
        if (escala == 2) {
          for (final texto in ['Tablero', 'Citas', 'Medicina', 'Perfil']) {
            expect(find.text(texto).last.hitTestable(), findsOneWidget);
          }
        }
        for (final cita in [true, false]) {
          final icono = cita ? Icons.event_outlined : Icons.medication_outlined;
          final nombre = cita ? 'Control de prueba' : 'Ejemplo A';
          final guardar = cita ? 'Guardar cita' : 'Guardar medicamento';
          await ir(icono);
          await boton(cita ? 'Nueva cita' : 'Nuevo medicamento');
          await controles();
          await boton(guardar);
          expect(find.text('Elige la fecha y la hora.'), findsOneWidget);
          await campo(0, nombre);
          await campo(1, 'Prueba');
          await fecha();
          if (!cita) await boton('12 h');
          await controles();
          await boton(guardar);
          expect(find.text(nombre), findsOneWidget);
          await ir(Icons.home_outlined);
          await t.scrollUntilVisible(
            find.text(nombre),
            160,
            scrollable: find.byType(Scrollable).first,
          );
          await t.pumpAndSettle();
          expect(find.text(nombre), findsOneWidget);
          await ir(icono);
          await controles();
          await boton('Editar');
          await campo(0, '$nombre B');
          await tap(find.byType(SwitchListTile));
          await boton('Guardar cambios');
          expect(find.text(cita ? 'Completada' : 'Inactivo'), findsOneWidget);
          await ir(Icons.home_outlined);
          final vacio = find.text(
            cita ? 'Sin citas próximas' : 'Sin medicamentos activos',
          );
          await t.scrollUntilVisible(
            vacio,
            160,
            scrollable: find.byType(Scrollable).first,
          );
          await t.pumpAndSettle();
          expect(vacio, findsOneWidget);
          expect(find.text('$nombre B'), findsNothing);
          await ir(icono);
          await boton('Eliminar');
          await controles();
          await boton('Cancelar');
          expect(find.text('$nombre B'), findsOneWidget);
          if (cita) {
            await boton('Eliminar');
            await boton('Eliminar');
            expect(find.text('Aún no tienes citas'), findsOneWidget);
          }
        }
        Future<void> salir() async {
          await ir(Icons.person_outline);
          await t.scrollUntilVisible(
            find.text('Cerrar sesión'),
            140,
            scrollable: find.byType(Scrollable).first,
          );
          await t.pumpAndSettle();
          await controles();
          await boton('Cerrar sesión');
        }

        await salir();
        await cuenta('dos');
        await ir(Icons.medication_outlined);
        expect(find.text('Aún no tienes medicamentos'), findsOneWidget);
        await salir();
        await campo(0, 'uno@example.org');
        await campo(1, clave);
        await boton('Iniciar sesión');
        await ir(Icons.medication_outlined);
        expect(find.text('Ejemplo A B'), findsOneWidget);
        await boton('Eliminar');
        await boton('Eliminar');
        expect(find.text('Aún no tienes medicamentos'), findsOneWidget);
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox.shrink());
        await t.pumpAndSettle();
      },
    );
  }
}
