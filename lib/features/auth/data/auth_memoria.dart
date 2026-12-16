import 'dart:async';
import '../domain/usuario.dart';
import 'auth_repository.dart';

/// Solo para ensayos con datos ficticios, sin persistencia en disco.
class AuthMemoria implements AuthRepository {
  final _sesiones = StreamController<Usuario?>();
  final _cuentas = <String, String>{};
  @override
  Stream<Usuario?> get cambios async* {
    yield null;
    yield* _sesiones.stream;
  }

  @override
  Future<void> iniciar(String correo, String clave) async {
    if (_cuentas[correo] != clave) {
      throw const ErrorAcceso('Revisa tus datos o crea una cuenta de prueba.');
    }
    _sesiones.add(Usuario(correo, correo, ''));
  }

  @override
  Future<void> registrar(String correo, String clave) async {
    if (_cuentas.containsKey(correo)) {
      throw const ErrorAcceso('Ya tienes una cuenta. Inicia sesión.');
    }
    _cuentas[correo] = clave;
    await iniciar(correo, clave);
  }

  @override
  Future<void> salir() async {
    _sesiones.add(null);
  }

  @override
  Future<void> cerrar() async {
    _cuentas.clear();
    await _sesiones.close();
  }
}
