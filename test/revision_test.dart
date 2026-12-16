import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salud_digital_epl/core/widgets/editor_agenda.dart';
import 'package:salud_digital_epl/core/widgets/lista_agenda.dart';
import 'package:salud_digital_epl/core/utils/validadores.dart';
import 'package:salud_digital_epl/features/citas/domain/cita.dart';
import 'package:salud_digital_epl/features/citas/data/citas_repository.dart';
import 'package:salud_digital_epl/features/citas/presentation/citas_bloc.dart';

class Intermitente extends CitasMemoria {
  int intentos = 0;
  @override
  Future<void> crear(Cita item) async {
    if (++intentos == 1) throw StateError('fallo');
    await super.crear(item);
  }
}

void main() {
  test('Ingreso permite clave existente y registro exige ocho', () {
    expect(Validadores.ingreso('abc123'), isNull);
    expect(Validadores.ingreso(''), isNotNull);
    expect(Validadores.contrasena('abc123'), isNotNull);
  });
  test('Fallo seguido de reintento crea una sola cita', () async {
    final repo = Intermitente();
    final bloc = CitasBloc(repo);
    await bloc.stream.firstWhere((s) => s is CitasCargadas);
    for (final ok in [false, true]) {
      final evento = CrearCita(
        Cita(id: '', especialidad: 'Control', fechaHora: DateTime(2030)),
      );
      bloc.add(evento);
      expect(await evento.resultado.future, ok);
    }
    expect(await repo.listar(), hasLength(1));
    await bloc.close();
    repo.dispose();
  });
  for (final cita in [true, false]) {
    testWidgets('Borrador tras fallo y foco inicial, cita=$cita', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      int veces = 0;
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => TextButton(
                onPressed: () => Navigator.push(
                  ctx,
                  MaterialPageRoute(
                    builder: (_) => EditorAgenda(
                      cita: cita,
                      editar: true,
                      nombre: '',
                      detalle: 'Prueba',
                      fecha: DateTime(2030),
                      marcado: false,
                      frecuencia: 8,
                      guardar: (n, d, f, m, h) async {
                        expect(n, 'Control');
                        expect(d, 'Prueba');
                        expect(f, DateTime(2030));
                        return ++veces == 2;
                      },
                    ),
                  ),
                ),
                child: const Text('Abrir'),
              ),
            ),
          ),
        ),
      );
      Future<void> tap(String label) async {
        final b = find.text(label);
        await t.pumpAndSettle();
        await Scrollable.ensureVisible(t.element(b), alignment: 0.5);
        await t.pumpAndSettle();
        await t.tap(b);
        await t.pumpAndSettle();
      }

      await tap('Abrir');
      await tap('Guardar cambios');
      final campo = find.byType(EditableText).first;
      expect(t.widget<EditableText>(campo).focusNode.hasFocus, isTrue);
      await t.enterText(campo, 'Control');
      await tap('Guardar cambios');
      expect(find.text('Control'), findsOneWidget);
      expect(find.textContaining('No se pudo guardar'), findsOneWidget);
      await tap('Guardar cambios');
      expect(find.text('Abrir'), findsOneWidget);
      expect(veces, 2);
    });
  }
  testWidgets('Acciones y diálogo distinguen nombres repetidos', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              for (final h in [8, 9])
                FichaAgenda(
                  nombre: 'Control',
                  fecha: DateTime(2030, 1, 1, h),
                  tipo: 'cita',
                  detalle: '',
                  estado: 'Programada',
                  icono: Icons.schedule,
                  editar: () {},
                  eliminar: () => fail('cancelado'),
                  bloqueado: false,
                ),
            ],
          ),
        ),
      ),
    );
    expect(
      find.bySemanticsLabel(RegExp('Editar cita Control.*08:00')),
      findsOneWidget,
    );
    await t.tap(find.bySemanticsLabel(RegExp('Eliminar cita Control.*09:00')));
    await t.pumpAndSettle();
    expect(find.textContaining(RegExp('Se quitará.*09:00')), findsOneWidget);
    await t.tap(find.text('Cancelar'));
    await t.pumpAndSettle();
    expect(find.byType(FichaAgenda), findsNWidgets(2));
  });
}
