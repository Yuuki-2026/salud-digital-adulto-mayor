import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/usuario.dart';
import '../data/auth_repository.dart';

sealed class EventoSesion {}

class VerificarSesion extends EventoSesion {}

class SesionCambiada extends EventoSesion {
  SesionCambiada(this.usuario);
  final Usuario? usuario;
}

class _Fallo extends EventoSesion {}

sealed class Credenciales extends EventoSesion {
  Credenciales(this.correo, this.clave);
  final String correo, clave;
}

class IniciarSesion extends Credenciales {
  IniciarSesion(super.correo, super.clave);
}

class RegistrarUsuario extends Credenciales {
  RegistrarUsuario(super.correo, super.clave);
}

class CerrarSesion extends EventoSesion {}

sealed class EstadoSesion {}

class SesionVerificando extends EstadoSesion {}

class SesionIniciando extends EstadoSesion {}

class SesionRegistrando extends EstadoSesion {}

class SesionSinUsuario extends EstadoSesion {}

class SesionConUsuario extends EstadoSesion {
  SesionConUsuario(this.usuario, {this.error});
  final Usuario usuario;
  final String? error;
}

class SesionError extends EstadoSesion {
  SesionError(this.mensaje);
  final String mensaje;
}

class SesionBloc extends Bloc<EventoSesion, EstadoSesion> {
  SesionBloc(this._repo) : super(SesionVerificando()) {
    on<VerificarSesion>((event, emit) {
      _sub ??= _repo.cambios.listen(
        (u) => add(SesionCambiada(u)),
        onError: (Object _) => add(_Fallo()),
      );
    });
    on<_Fallo>(
      (e, emit) => emit(
        SesionError('No se pudo verificar la sesión. Vuelve a iniciar la app.'),
      ),
    );
    on<SesionCambiada>((e, emit) {
      final u = e.usuario;
      emit(u == null ? SesionSinUsuario() : SesionConUsuario(u));
    });
    on<Credenciales>((event, emit) async {
      if (state is! SesionSinUsuario && state is! SesionError) return;
      final registro = event is RegistrarUsuario;
      emit(registro ? SesionRegistrando() : SesionIniciando());
      try {
        await (registro ? _repo.registrar : _repo.iniciar)(
          event.correo.trim().toLowerCase(),
          event.clave,
        );
      } on ErrorAcceso catch (e) {
        emit(SesionError(e.mensaje));
      } catch (_) {
        emit(SesionError('No se pudo acceder. Inténtalo de nuevo.'));
      }
    });
    on<CerrarSesion>((event, emit) async {
      final actual = state;
      if (actual is! SesionConUsuario || _saliendo) return;
      _saliendo = true;
      try {
        await _repo.salir();
      } catch (_) {
        if (state == actual) {
          emit(
            SesionConUsuario(
              actual.usuario,
              error: 'No se cerró la sesión. Vuelve a intentarlo.',
            ),
          );
        }
      } finally {
        _saliendo = false;
      }
    });
  }
  final AuthRepository _repo;
  StreamSubscription<Usuario?>? _sub;
  bool _saliendo = false;
  @override
  Future<void> close() async {
    await _sub?.cancel();
    await super.close();
    await _repo.cerrar();
  }
}
