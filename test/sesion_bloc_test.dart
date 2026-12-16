import 'dart:async';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salud_digital_epl/features/auth/data/auth_repository.dart';
import 'package:salud_digital_epl/features/auth/domain/usuario.dart';
import 'package:salud_digital_epl/features/auth/presentation/sesion_bloc.dart';

const usuario = Usuario('ensayo', 'ensayo@example.org', '');

class RepositorioDePrueba implements AuthRepository {
  final flujo = StreamController<Usuario?>.broadcast();
  bool fallo = false;
  @override
  Stream<Usuario?> get cambios => flujo.stream;
  @override
  Future<void> iniciar(String correo, String clave) async =>
      throw const ErrorAcceso('Inténtalo de nuevo.');
  @override
  Future<void> registrar(String correo, String clave) async =>
      flujo.add(usuario);
  @override
  Future<void> salir() async {
    if (fallo) throw StateError('sin conexión');
    flujo.add(null);
  }

  @override
  Future<void> cerrar() async {
    await flujo.close();
  }
}

void main() {
  late RepositorioDePrueba repo;
  setUp(() {
    repo = RepositorioDePrueba();
  });
  blocTest<SesionBloc, EstadoSesion>(
    'Recupera una sesión existente sin registrar de nuevo',
    build: () => SesionBloc(repo),
    act: (bloc) {
      bloc.add(VerificarSesion());
      scheduleMicrotask(() => repo.flujo.add(usuario));
    },
    expect: () => [
      isA<SesionConUsuario>().having((s) => s.usuario.id, 'uid', 'ensayo'),
    ],
  );
  blocTest<SesionBloc, EstadoSesion>(
    'Si falla el cierre no declara la sesión cerrada',
    build: () => SesionBloc(repo),
    seed: () => SesionConUsuario(usuario),
    act: (bloc) {
      repo.fallo = true;
      bloc.add(CerrarSesion());
    },
    expect: () => [
      isA<SesionConUsuario>().having((s) => s.error, 'mensaje', isNotNull),
    ],
  );
  blocTest<SesionBloc, EstadoSesion>(
    'Un error de acceso se puede mostrar en español',
    build: () => SesionBloc(repo),
    seed: () => SesionSinUsuario(),
    act: (bloc) => bloc.add(IniciarSesion(usuario.correo, '')),
    expect: () => [
      isA<SesionIniciando>(),
      isA<SesionError>().having(
        (s) => s.mensaje,
        'mensaje',
        'Inténtalo de nuevo.',
      ),
    ],
  );
}
