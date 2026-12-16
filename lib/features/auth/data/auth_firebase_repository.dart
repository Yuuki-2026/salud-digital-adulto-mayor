import 'package:firebase_auth/firebase_auth.dart';
import '../domain/usuario.dart';
import 'auth_repository.dart';

class AuthFirebaseRepository implements AuthRepository {
  final _auth = FirebaseAuth.instance;
  @override
  Stream<Usuario?> get cambios => _auth.authStateChanges().map(
    (u) =>
        u == null ? null : Usuario(u.uid, u.email ?? '', u.displayName ?? ''),
  );
  Future<void> _ejecutar(Future<void> Function() tarea) async {
    try {
      await tarea();
    } on FirebaseAuthException catch (e) {
      throw ErrorAcceso(switch (e.code) {
        'invalid-email' => 'Revisa el formato de tu correo.',
        'email-already-in-use' =>
          'Este correo ya está registrado. Inicia sesión.',
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => 'Revisa tu correo y contraseña.',
        'weak-password' => 'Elige una contraseña más segura.',
        'too-many-requests' =>
          'Espera unos minutos antes de volver a intentar.',
        'network-request-failed' =>
          'Revisa tu conexión a internet e inténtalo de nuevo.',
        'user-disabled' =>
          'Esta cuenta está deshabilitada. Consulta al administrador.',
        _ => 'No se pudo completar la solicitud. Inténtalo de nuevo.',
      });
    }
  }

  @override
  Future<void> iniciar(String correo, String clave) => _ejecutar(() async {
    await _auth.signInWithEmailAndPassword(email: correo, password: clave);
  });
  @override
  Future<void> registrar(String correo, String clave) => _ejecutar(() async {
    await _auth.createUserWithEmailAndPassword(email: correo, password: clave);
  });
  @override
  Future<void> salir() => _ejecutar(_auth.signOut);
  @override
  Future<void> cerrar() async {}
}
