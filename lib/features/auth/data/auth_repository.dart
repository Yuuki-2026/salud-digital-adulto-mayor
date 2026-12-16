import '../domain/usuario.dart';

abstract interface class AuthRepository {
  Stream<Usuario?> get cambios;
  Future<void> iniciar(String correo, String clave);
  Future<void> registrar(String correo, String clave);
  Future<void> salir();
  Future<void> cerrar();
}

class ErrorAcceso implements Exception {
  const ErrorAcceso(this.mensaje);
  final String mensaje;
}
