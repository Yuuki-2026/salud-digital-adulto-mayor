import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salud_digital_epl/app.dart';
import 'package:salud_digital_epl/core/theme/app_theme.dart';
import 'package:salud_digital_epl/home_shell.dart';

void main() {
  test(
    'Contraste del texto de las superficies principales en los cuatro temas',
    () {
      for (final tema in [
        AppTheme.claro,
        AppTheme.oscuro,
        AppTheme.altoContrasteClaro,
        AppTheme.altoContrasteOscuro,
      ]) {
        final c = tema.colorScheme;
        for (final par in [
          (c.primary, c.onPrimary),
          (c.surface, c.onSurface),
          (c.primaryContainer, c.onPrimaryContainer),
          (c.tertiaryContainer, c.onTertiaryContainer),
          (c.surfaceContainerLow, c.error),
          (c.surface, c.primary),
          (c.surfaceContainer, c.onSurface),
        ]) {
          final a = par.$1.computeLuminance(), b = par.$2.computeLuminance();
          expect(
            (max(a, b) + 0.05) / (min(a, b) + 0.05),
            greaterThanOrEqualTo(4.5),
          );
        }
      }
    },
  );
  testWidgets('Menú ampliado con nombres visibles y selección al 200 %', (
    t,
  ) async {
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.claro,
        home: const HomeShell(
          ruta: '/medicamentos',
          demo: true,
          child: SizedBox(),
        ),
      ),
    );
    await t.pumpAndSettle();
    for (final nombre in secciones) {
      final destino = find.bySemanticsLabel(nombre);
      expect(destino, findsOneWidget);
      expect(
        t.getSemantics(destino),
        isSemantics(
          label: nombre,
          isButton: true,
          isFocusable: true,
          hasTapAction: true,
          isSelected: nombre == 'Medicamentos',
          hasSelectedState: true,
        ),
      );
    }
    for (final nombre in secciones) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(
        t.getSemantics(find.bySemanticsLabel(nombre)),
        isSemantics(isFocused: true),
      );
    }
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    expect(t.takeException(), isNull);
  });

  testWidgets('Controles de acceso con etiqueta y área táctil Android', (
    t,
  ) async {
    final semantica = t.ensureSemantics();
    try {
      await t.pumpWidget(const AppSalud());
      await t.pumpAndSettle();
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    } finally {
      semantica.dispose();
    }
  });
}
