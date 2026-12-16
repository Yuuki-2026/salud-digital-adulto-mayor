import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/citas_repository.dart';
import '../domain/cita.dart';

sealed class EventoCitas {}

class CargarCitas extends EventoCitas {}

class CitasCambiaron extends EventoCitas {
  CitasCambiaron(this.lista);
  final List<Cita> lista;
}

class _Fallo extends EventoCitas {}

sealed class CambioCitas extends EventoCitas {
  final resultado = Completer<bool>();
}

class CrearCita extends CambioCitas {
  CrearCita(this.item);
  final Cita item;
}

class ActualizarCita extends CambioCitas {
  ActualizarCita(this.item);
  final Cita item;
}

class EliminarCita extends CambioCitas {
  EliminarCita(this.id);
  final String id;
}

sealed class EstadoCitas {}

class CitasInicial extends EstadoCitas {}

class CitasCargando extends EstadoCitas {}

class CitasError extends EstadoCitas {}

class CitasCargadas extends EstadoCitas {
  CitasCargadas(this.lista, {this.guardando = false, this.aviso});
  final List<Cita> lista;
  final bool guardando;
  final String? aviso;
}

class CitasBloc extends Bloc<EventoCitas, EstadoCitas> {
  CitasBloc(this.repo) : super(CitasInicial()) {
    on<CargarCitas>((e, emit) async {
      if (state is CitasCargando) return;
      emit(CitasCargando());
      await _sub?.cancel();
      if (isClosed) return;
      _sub = repo.watch().listen(
        (lista) => add(CitasCambiaron(lista)),
        onError: (Object _) => add(_Fallo()),
      );
    });
    on<_Fallo>((e, emit) => emit(CitasError()));
    on<CitasCambiaron>(
      (e, emit) => emit(CitasCargadas(e.lista, guardando: _ocupado)),
    );
    on<CambioCitas>((e, emit) async {
      final actual = state;
      if (_ocupado || actual is! CitasCargadas) {
        if (actual is CitasError) add(CargarCitas());
        e.resultado.complete(false);
        return;
      }
      _ocupado = true;
      emit(CitasCargadas(actual.lista, guardando: true));
      String? aviso;
      try {
        await switch (e) {
          CrearCita() => repo.crear(e.item),
          ActualizarCita() => repo.actualizar(e.item),
          EliminarCita() => repo.eliminar(e.id),
        };
      } catch (_) {
        aviso =
            'No se pudo guardar el cambio. Revisa el acceso y vuelve a intentarlo.';
      } finally {
        _ocupado = false;
        e.resultado.complete(aviso == null);
      }
      final ultimo = state;
      if (ultimo is CitasCargadas) {
        emit(CitasCargadas(ultimo.lista, aviso: aviso));
      }
    });
    add(CargarCitas());
  }
  final CitasRepository repo;
  bool _ocupado = false;
  StreamSubscription<List<Cita>>? _sub;
  @override
  Future<void> close() async {
    await _sub?.cancel();
    await super.close();
  }
}
