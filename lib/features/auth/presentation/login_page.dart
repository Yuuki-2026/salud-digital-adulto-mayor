import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/validadores.dart';
import '../../../core/widgets/aviso_configuracion.dart';
import 'sesion_bloc.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.demo});
  final bool demo;
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final form = GlobalKey<FormState>();
  final correo = TextEditingController(),
      clave = TextEditingController(),
      confirmar = TextEditingController();
  bool registro = false, mostrar = false, ocultarError = false;
  @override
  void dispose() {
    correo.dispose();
    clave.dispose();
    confirmar.dispose();
    super.dispose();
  }

  void enviar() {
    if (!form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => ocultarError = false);
    context.read<SesionBloc>().add(
      registro
          ? RegistrarUsuario(correo.text, clave.text)
          : IniciarSesion(correo.text, clave.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final estado = context.watch<SesionBloc>().state;
    final espera = estado is SesionIniciando || estado is SesionRegistrando;
    final tema = Theme.of(context);
    final accion = registro ? 'Crear cuenta' : 'Iniciar sesión';
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: AutofillGroup(
                child: Form(
                  key: form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        Icons.calendar_month_rounded,
                        size: 54,
                        color: tema.colorScheme.primary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Salud Digital Adulto Mayor',
                        textAlign: TextAlign.center,
                        style: tema.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Tus citas y medicamentos en un solo lugar',
                        textAlign: TextAlign.center,
                      ),
                      if (widget.demo)
                        const Padding(
                          padding: EdgeInsets.only(top: 16),
                          child: AvisoConfiguracion(
                            mensaje:
                                'Firebase no está configurado para esta sesión. Usa datos ficticios. Al cerrar la app se borran los datos de prueba.',
                          ),
                        ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: correo,
                        enabled: !espera,
                        validator: Validadores.correo,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Correo electrónico',
                          errorMaxLines: 4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: clave,
                        enabled: !espera,
                        obscureText: !mostrar,
                        validator: registro
                            ? Validadores.contrasena
                            : Validadores.ingreso,
                        autofillHints: [
                          registro
                              ? AutofillHints.newPassword
                              : AutofillHints.password,
                        ],
                        onFieldSubmitted: (_) {
                          if (!registro) enviar();
                        },
                        textInputAction: registro
                            ? TextInputAction.next
                            : TextInputAction.done,
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          helperText: registro ? 'Mínimo 8 caracteres' : null,
                          helperMaxLines: 3,
                          errorMaxLines: 4,
                          suffixIcon: IconButton(
                            tooltip: mostrar
                                ? 'Ocultar contraseña'
                                : 'Mostrar contraseña',
                            onPressed: () => setState(() => mostrar = !mostrar),
                            icon: Icon(
                              mostrar ? Icons.visibility_off : Icons.visibility,
                            ),
                          ),
                        ),
                      ),
                      if (registro) ...[
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: confirmar,
                          enabled: !espera,
                          obscureText: !mostrar,
                          validator: (v) =>
                              Validadores.confirmacion(v, clave.text),
                          onFieldSubmitted: (_) => enviar(),
                          decoration: const InputDecoration(
                            labelText: 'Repite la contraseña',
                            errorMaxLines: 4,
                          ),
                        ),
                      ],
                      if (estado is SesionError && !ocultarError)
                        Semantics(
                          liveRegion: true,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(
                              estado.mensaje,
                              style: TextStyle(color: tema.colorScheme.error),
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: espera ? null : enviar,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(48, 56),
                        ),
                        child: Text(
                          espera ? 'Un momento…' : accion,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      TextButton(
                        onPressed: espera
                            ? null
                            : () {
                                form.currentState!.reset();
                                clave.clear();
                                confirmar.clear();
                                setState(() {
                                  registro = !registro;
                                  mostrar = false;
                                  ocultarError = true;
                                });
                              },
                        child: Text(
                          registro ? 'Ya tengo cuenta' : 'Crear una cuenta',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
