import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

const secciones = ['Tablero', 'Citas', 'Medicamentos', 'Perfil'];
const rutas = ['/tablero', '/citas', '/medicamentos', '/perfil'];
const iconos = [
  Icons.home_outlined,
  Icons.event_outlined,
  Icons.medication_outlined,
  Icons.person_outline,
];

class HomeShell extends StatelessWidget {
  const HomeShell({
    super.key,
    required this.ruta,
    required this.child,
    required this.demo,
  });
  final String ruta;
  final Widget child;
  final bool demo;
  @override
  Widget build(BuildContext context) {
    final i = rutas.indexOf(ruta);
    final compacto =
        MediaQuery.sizeOf(context).width < 320 ||
        MediaQuery.textScalerOf(context).scale(14) > 18;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          compacto && i == 2 ? 'Medicina' : secciones[i],
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
        actions: [
          if (demo)
            const Tooltip(
              message: 'Modo de prueba sin conexión',
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Icon(Icons.cloud_off),
              ),
            ),
        ],
      ),
      body: SafeArea(child: child),
      bottomNavigationBar: compacto
          ? _MenuAmpliado(actual: i)
          : NavigationBar(
              selectedIndex: i,
              onDestinationSelected: (j) => context.go(rutas[j]),
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: [
                for (var j = 0; j < 4; j++)
                  NavigationDestination(
                    icon: Icon(iconos[j]),
                    label: j == 2 && MediaQuery.sizeOf(context).width < 460
                        ? 'Medicina'
                        : secciones[j],
                    tooltip: secciones[j],
                  ),
              ],
            ),
    );
  }
}

/// Dos filas mantienen visibles los nombres sin reducir la escala del sistema.
class _MenuAmpliado extends StatelessWidget {
  const _MenuAmpliado({required this.actual});
  final int actual;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Material(
      color: colores.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final inicio in [0, 2])
              Row(
                children: [
                  for (final j in [inicio, inicio + 1])
                    Expanded(child: _destino(context, j)),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _destino(BuildContext context, int j) {
    final colores = Theme.of(context).colorScheme;
    final elegido = actual == j;
    final tinta = elegido ? colores.onPrimary : colores.onSurface;
    void abrir() => context.go(rutas[j]);

    return Semantics(
      selected: elegido,
      button: true,
      label: secciones[j],
      child: Material(
        color: elegido ? colores.primary : colores.surfaceContainer,
        child: InkWell(
          onTap: abrir,
          child: ExcludeSemantics(
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(iconos[j], color: tinta),
                  Text(
                    j == 2 ? 'Medicina' : secciones[j],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: elegido ? FontWeight.bold : FontWeight.normal,
                      color: tinta,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
