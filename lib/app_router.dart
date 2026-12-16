import 'agenda_sesion.dart';
import 'features/citas/presentation/citas_page.dart';
import 'features/medicamentos/presentation/medicamentos_page.dart';
import 'features/tablero/presentation/tablero_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'core/pages/pagina_error.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/auth/presentation/sesion_bloc.dart';
import 'features/auth/presentation/splash_page.dart';
import 'features/perfil/presentation/perfil_page.dart';
import 'home_shell.dart';
import 'router_refresh.dart';

String? destino(EstadoSesion estado, String ruta) {
  if (!['/', '/acceso', ...rutas].contains(ruta)) return null;
  if (estado is SesionVerificando) return ruta == '/' ? null : '/';
  if (estado is SesionConUsuario) {
    return rutas.contains(ruta) ? null : '/tablero';
  }
  return ruta == '/acceso' ? null : '/acceso';
}

class AppRouter {
  AppRouter(this.sesion, this.demo);
  final SesionBloc sesion;
  final bool demo;
  late final agenda = AgendaSesion(demo);
  late final refresh = RouterRefresh(sesion.stream);
  late final router = GoRouter(
    refreshListenable: refresh,
    initialLocation: '/',
    redirect: (_, state) => destino(sesion.state, state.matchedLocation),
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SplashPage()),
      GoRoute(
        path: '/acceso',
        builder: (_, _) => LoginPage(demo: demo),
      ),
      ShellRoute(
        builder: (_, state, child) {
          final actual = sesion.state;
          if (actual is! SesionConUsuario) return const SizedBox.shrink();
          return agenda.abrir(
            actual.usuario.id,
            HomeShell(ruta: state.matchedLocation, demo: demo, child: child),
          );
        },
        routes: [
          GoRoute(path: '/tablero', builder: (_, _) => const TableroPage()),
          GoRoute(path: '/citas', builder: (_, _) => const CitasPage()),
          GoRoute(
            path: '/medicamentos',
            builder: (_, _) => const MedicamentosPage(),
          ),
          GoRoute(
            path: '/perfil',
            builder: (_, _) => PerfilPage(demo: demo),
          ),
        ],
      ),
    ],
    errorBuilder: (_, state) => PaginaError(ubicacion: state.uri.toString()),
  );
  void dispose() {
    router.dispose();
    refresh.dispose();
    agenda.dispose();
  }
}
