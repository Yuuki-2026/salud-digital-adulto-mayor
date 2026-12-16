import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../auth/presentation/sesion_bloc.dart';

class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key, required this.demo});
  final bool demo;
  @override
  Widget build(BuildContext context) {
    final estado = context.watch<SesionBloc>().state;
    if (estado is! SesionConUsuario) return const SizedBox.shrink();
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Icon(Icons.account_circle_outlined, size: 68),
        const SizedBox(height: 16),
        Text(
          estado.usuario.correo,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        Text(
          demo ? 'Cuenta temporal de prueba' : 'Sesión de Firebase',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 28),
        if (estado.error != null)
          Semantics(liveRegion: true, child: Text(estado.error!)),
        OutlinedButton.icon(
          onPressed: () => context.read<SesionBloc>().add(CerrarSesion()),
          icon: const Icon(Icons.logout),
          label: const Text('Cerrar sesión'),
        ),
      ],
    );
  }
}
