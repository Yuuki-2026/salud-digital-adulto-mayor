# Salud Digital del Adulto Mayor

Aplicación Android en español para organizar citas y horarios de medicamentos. El tablero muestra la siguiente cita programada, el primer horario activo registrado y los totales de la agenda. Si el horario ya pasó, la tarjeta lo indica sin modificarlo.

**Ensayo académico · Flutter 3.47.2 · Dart 3.13.2 · Android**

## Probar la aplicación

**[Descargar APK de ensayo para Android](https://github.com/Yuuki-2026/salud-digital-adulto-mayor/raw/refs/heads/main/apk/Salud_Digital_DEMO.apk)** · ARM64 y x86_64 · 36,3 MiB · modo local sin configuración de Firebase.

SHA-256 de la APK `78589fd846b27b4c45c78e1dee5d062b97bba5bfc5c6f5cc8bc7601d4b643ec2`

La versión DEMO funciona en memoria. Crea una cuenta ficticia con un correo de ejemplo y una contraseña de ocho caracteres o más. Agrega una cita y un medicamento, vuelve al tablero y comprueba qué cambia al completar la cita o desactivar el medicamento. Puedes cerrar sesión y volver a entrar mientras siga abierto el proceso. Al detener la aplicación se pierden los datos locales.

Usa exclusivamente datos ficticios. La aplicación no prescribe, recalcula dosis ni proporciona recordatorios en segundo plano.

## Ejecutar desde el código

Requiere Flutter, JDK 17, Android SDK y un dispositivo o emulador. Para reproducir la verificación de esta copia pública usa la versión indicada en `.fvmrc`.

```sh
flutter pub get --enforce-lockfile
flutter analyze --no-pub
flutter test --no-pub -r expanded
flutter run --dart-define=DEMO=true
```

Para generar una APK local para ARM64 y x86_64 usa el siguiente comando.

```sh
flutter build apk --release --dart-define=DEMO=true --target-platform android-arm64,android-x64
```

La configuración de Android utiliza firma de desarrollo para ensayos. Para distribuir en una tienda se necesita una configuración de firma propia.

## Conectar Firebase opcionalmente

Registra el paquete `pe.edu.uandina.salud_digital_epl` en un proyecto propio. Activa Authentication con correo y contraseña y configura Firestore con las reglas de propietario de `firestore.rules`. Coloca tu archivo en `android/app/google-services.json` y ejecuta `flutter run` sin el parámetro DEMO. La configuración de Firebase queda fuera de Git.

## Cómo se organiza

- **Sesión y navegación.** GoRouter protege las rutas. Cada UID recibe sus propios BLoC de citas y medicamentos.
- **Datos.** Los repositorios publican listas mediante streams. Firestore separa las colecciones en `usuarios/{uid}/citas` y `usuarios/{uid}/medicamentos`. El tablero se calcula a partir de ambas listas.
- **Formularios.** El editor espera confirmación antes de cerrarse. Si la escritura falla, conserva el borrador mientras permanezca abierto.
- **Accesibilidad.** El menú cambia a dos filas con texto ampliado. Las acciones de edición y eliminación identifican el registro por nombre, fecha y hora.

## Verificación y documentos

Se aprobaron [26 pruebas](docs/evidencias/test_c6.txt) y el [análisis](docs/evidencias/analyze_c6.txt) terminó sin observaciones. Se probaron flujos al 100 % y 200 %, aislamiento entre cuentas, errores de guardado y reintento. Queda pendiente recorrer toda la app con TalkBack en un dispositivo físico.

[Plan](docs/PLAN.md) · [Diseño](docs/DISENO.md) · [Decisión de arquitectura](docs/adr/001-agenda.md) · [Guion del ensayo](docs/GUION_DEMO.md) · [Segunda opinión](docs/evidencias/SEGUNDA_OPINION_C6.md) · [Registro de IA](REGISTRO_IA.md) · [Declaración pública](DECLARACION_IA.md)

Esta copia pública usa el bloqueo de dependencias de la verificación de C6. El paquete académico privado conserva el bloqueo original de Flutter 3.41.2, la declaración personal y las evidencias del emulador.
