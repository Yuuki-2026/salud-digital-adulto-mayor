import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/medicamentos_repository.dart';
import '../domain/medicamento.dart';

sealed class EventoMedicamentos {}

class CargarMedicamentos extends EventoMedicamentos {}

class MedicamentosCambiaron extends EventoMedicamentos {
  MedicamentosCambiaron(this.lista);
  final List<Medicamento> lista;
}

class _Fallo extends EventoMedicamentos {}

sealed class CambioMedicamentos extends EventoMedicamentos {
  final resultado = Completer<bool>();
}

class CrearMedicamento extends CambioMedicamentos {
  CrearMedicamento(this.item);
  final Medicamento item;
}

class ActualizarMedicamento extends CambioMedicamentos {
  ActualizarMedicamento(this.item);
  final Medicamento item;
}

class EliminarMedicamento extends CambioMedicamentos {
  EliminarMedicamento(this.id);
  final String id;
}

sealed class EstadoMedicamentos {}

class MedicamentosInicial extends EstadoMedicamentos {}

class MedicamentosCargando extends EstadoMedicamentos {}

class MedicamentosError extends EstadoMedicamentos {}

class MedicamentosCargados extends EstadoMedicamentos {
  MedicamentosCargados(this.lista, {this.guardando = false, this.aviso});
  final List<Medicamento> lista;
  final bool guardando;
  final String? aviso;
}

class MedicamentosBloc extends Bloc<EventoMedicamentos, EstadoMedicamentos> {
  MedicamentosBloc(this.repo) : super(MedicamentosInicial()) {
    on<CargarMedicamentos>((e, emit) async {
      if (state is MedicamentosCargando) return;
      emit(MedicamentosCargando());
      await _sub?.cancel();
      if (isClosed) return;
      _sub = repo.watch().listen(
        (lista) => add(MedicamentosCambiaron(lista)),
        onError: (Object _) => add(_Fallo()),
      );
    });
    on<_Fallo>((e, emit) => emit(MedicamentosError()));
    on<MedicamentosCambiaron>(
      (e, emit) => emit(MedicamentosCargados(e.lista, guardando: _ocupado)),
    );
    on<CambioMedicamentos>((e, emit) async {
      final actual = state;
      if (_ocupado || actual is! MedicamentosCargados) {
        if (actual is MedicamentosError) add(CargarMedicamentos());
        e.resultado.complete(false);
        return;
      }
      _ocupado = true;
      emit(MedicamentosCargados(actual.lista, guardando: true));
      String? aviso;
      try {
        await switch (e) {
          CrearMedicamento() => repo.crear(e.item),
          ActualizarMedicamento() => repo.actualizar(e.item),
          EliminarMedicamento() => repo.eliminar(e.id),
        };
      } catch (_) {
        aviso =
            'No se pudo guardar el cambio. Revisa el acceso y vuelve a intentarlo.';
      } finally {
        _ocupado = false;
        e.resultado.complete(aviso == null);
      }
      final ultimo = state;
      if (ultimo is MedicamentosCargados) {
        emit(MedicamentosCargados(ultimo.lista, aviso: aviso));
      }
    });
    add(CargarMedicamentos());
  }
  final MedicamentosRepository repo;
  bool _ocupado = false;
  StreamSubscription<List<Medicamento>>? _sub;
  @override
  Future<void> close() async {
    await _sub?.cancel();
    await super.close();
  }
}
