import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/citas/data/citas_repository.dart';
import 'features/citas/presentation/citas_bloc.dart';
import 'features/medicamentos/data/medicamentos_repository.dart';
import 'features/medicamentos/presentation/medicamentos_bloc.dart';

/// La memoria dura lo mismo que AppSalud. Cada acceso abre dos BLoC nuevos.
class AgendaSesion {
  AgendaSesion(this.demo);
  final bool demo;
  final _citas = <String, CitasMemoria>{};
  final _medicamentos = <String, MedicamentosMemoria>{};
  Widget abrir(String uid, Widget contenido) => MultiBlocProvider(
    key: ValueKey(uid),
    providers: [
      BlocProvider(
        create: (_) => CitasBloc(
          demo
              ? _citas.putIfAbsent(uid, CitasMemoria.new)
              : FirestoreCitasRepository(uid),
        ),
      ),
      BlocProvider(
        create: (_) => MedicamentosBloc(
          demo
              ? _medicamentos.putIfAbsent(uid, MedicamentosMemoria.new)
              : FirestoreMedicamentosRepository(uid),
        ),
      ),
    ],
    child: contenido,
  );
  void dispose() {
    for (final repo in _citas.values) {
      repo.dispose();
    }
    for (final repo in _medicamentos.values) {
      repo.dispose();
    }
  }
}
