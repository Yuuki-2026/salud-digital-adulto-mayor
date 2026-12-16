import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_router.dart';
import 'core/theme/app_theme.dart';
import 'firebase_bootstrap.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/auth/data/auth_firebase_repository.dart';
import 'features/auth/data/auth_memoria.dart';
import 'features/auth/presentation/sesion_bloc.dart';

class AppSalud extends StatefulWidget {
  const AppSalud({
    super.key,
    this.resultadoFirebase = ResultadoFirebase.noConfigurado,
  });

  final ResultadoFirebase resultadoFirebase;

  @override
  State<AppSalud> createState() => _AppSaludState();
}

class _AppSaludState extends State<AppSalud> {
  late final SesionBloc sesion;
  late final AppRouter _router;

  @override
  void initState() {
    super.initState();
    final demo = !widget.resultadoFirebase.inicializado;
    sesion = SesionBloc(demo ? AuthMemoria() : AuthFirebaseRepository());
    _router = AppRouter(sesion, demo);
    sesion.add(VerificarSesion());
  }

  @override
  void dispose() {
    _router.dispose();
    sesion.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: sesion,
      child: MaterialApp.router(
        title: 'Salud Digital Adulto Mayor',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.claro,
        darkTheme: AppTheme.oscuro,
        highContrastTheme: AppTheme.altoContrasteClaro,
        highContrastDarkTheme: AppTheme.altoContrasteOscuro,
        themeMode: ThemeMode.system,
        routerConfig: _router.router,
        locale: const Locale('es', 'PE'),
        supportedLocales: const [Locale('es', 'PE')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    );
  }
}
