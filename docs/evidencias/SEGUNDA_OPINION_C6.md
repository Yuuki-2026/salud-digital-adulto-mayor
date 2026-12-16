# Segunda opinión independiente · C6

**Desarrollo de Software II · SIS048 · Unidad III · Salud Digital**  
**Fecha y hora** 16/12/2026, 11:28–11:33 (Lima, UTC−05:00) · **Herramienta** OpenAI Codex · **Modelo** GPT-6

## Dictamen para C6

El proyecto permite seguir una decisión de diseño desde el plan hasta una prueba observable. Por ejemplo, el diseño prevé renovar los BLoC al cambiar de usuario, la implementación usa una clave por UID y la prueba de flujo alterna entre dos cuentas. El principal riesgo funcional que encontré es perder el borrador de una cita o un medicamento cuando falla la escritura. La primera mejora que verificaría es la recuperación de ese borrador.

La rúbrica **03_Rubrica_EPL_UnidadIII_SIS048_2026-II.docx.pdf**, pp. 8 y 10–11, asigna a C6 **2 de 20 puntos (10 %)**. Para el nivel excelente pide contexto revisado, plan y prompts trazables, cambios pequeños, verificación de cada salida, revisión crítica, segunda opinión y coherencia de la bitácora con el código. La consigna **01_Consigna_EPL_UnidadIII_SIS048_2026-II.docx.pdf**, pp. 5–6 y 10, distingue el producto, las pruebas y el proceso con IA.

Esta revisión aporta una segunda opinión documentada. El plan vincula bloques con prompts y comprobaciones, pero por sí solo no acredita la ejecución de cada iteración. La bitácora y revisiones previas quedaron excluidas por encargo. **No corresponde asignar una nota ni dar por probado el nivel excelente.** Tampoco se puede inferir que falten esos documentos.

## Alcance y método

Leí `AGENTS.md`, `README.md`, `pubspec.yaml`, `docs/PLAN.md` y `docs/DISENO.md`. Contrasté sus afirmaciones con las rutas, repositorios, DTO, BLoC, vistas, reglas locales y pruebas. Usé `.fvmrc` y `pubspec.lock` para identificar el entorno previsto. Las líneas se cuentan desde 1 y las rutas son relativas a `salud_digital_epl`. Trabajé en local, sin abrir credenciales, configuración privada de Android, bitácora ni evaluaciones previas. No cambié el proyecto ni Firebase.

## Verificación ejecutada

Usé copias temporales de los Dart de `lib/` y `test/`, `pubspec.yaml`, `pubspec.lock` y `analysis_options.yaml`. Faltaba `.dart_tool/package_config.json` en el original. La primera preparación aislada se interrumpió sin salida. El SDK disponible en PATH fue Flutter **3.47.2** con Dart **3.13.2**, frente a Flutter **3.41.2** en `.fvmrc`. Usé `--no-version-check` y desactivé la telemetría.

| Comando local | Código | Resultado observado |
|---|---:|---|
| `flutter pub get --offline --enforce-lockfile` | 65 | La resolución habría cambiado siete dependencias. No se pudieron ejecutar las verificaciones con el bloqueo exacto. |
| `flutter pub get --offline` | 0 | Resolución desde caché en otra copia temporal. |
| `flutter analyze --no-pub` | 0 | `No issues found! (ran in 66.5s)` |
| `flutter test --no-pub -r expanded` | 0 | `00:12 +20: All tests passed!` · 20 aprobadas, 0 fallidas. |

Cambios exclusivos de la copia de prueba respecto del bloqueo original — intl 0.20.2 → 0.20.3, matcher 0.12.18 → 0.12.20, meta 1.17.0 → 1.19.0, test 1.29.0 → 1.31.1, test_api 0.7.9 → 0.7.12, test_core 0.6.15 → 0.6.18 y vector_math 2.2.0 → 2.4.4. **Los resultados son válidos para este entorno alternativo.** No certifican la combinación fijada en el repositorio.

El flujo de widgets cubrió 390 × 760 al 100 % y 320 × 760 al 200 %, incluidas altas, ediciones, cambios de estado, tablero, cancelación y confirmación de borrado, salida y reingreso. Se aplicaron controles de área táctil Android y etiquetas en puntos del flujo (`test/flujo_test.dart:6–21,58–144`). No se generaron capturas porque la prueba opcional requiere `FUENTES` (`test/capturas_test.dart:9–12`).

## Hallazgos priorizados

Alta implica bloqueo del flujo principal o exposición demostrada de datos. Media indica un riesgo funcional o de accesibilidad con una condición identificable. Baja indica una mejora acotada o una brecha de cobertura. Los escenarios siguientes proceden de la lectura del código, salvo las ejecuciones expresamente indicadas. No se observó un hallazgo de severidad alta en el alcance revisado.

| ID y severidad | Archivo y líneas | Evidencia e impacto | Corrección y prueba recomendadas |
|---|---|---|---|
| H1 · Media | `lib/features/citas/presentation/citas_page.dart:10–19,82–92` y `citas_bloc.dart:65–86` en la misma carpeta. `lib/features/medicamentos/presentation/medicamentos_page.dart:10–21,85–96` y `medicamentos_bloc.dart:65–86` en esa carpeta | Ambos formularios devuelven el objeto con `Navigator.pop` antes de enviar el evento. Si se rechaza la escritura, el estado conserva la lista y un aviso, sin el borrador. Además, si durante la edición se pasa a estado de error de lectura, el controlador descarta el evento al no existir una lista cargada. | Conservar el borrador hasta confirmar el resultado, informar de una operación rechazada y permitir reintentar. Probar con un repositorio que falle una vez y con un error de lectura mientras el editor está abierto. Verificar que el segundo intento conserve campos y genere una sola escritura exitosa. |
| H2 · Media | `lib/features/tablero/domain/resumen_tablero.dart:35–41`, `lib/features/tablero/presentation/tablero_page.dart:73–82,143`, `test/resumen_tablero_test.dart:21–42` | El mínimo entre activos cumple el diseño. Sin embargo, a las 10:00, con horarios activos de 08:00 y 12:00 del mismo día, la tarjeta muestra el de las 08:00 como «Próximo medicamento» sin indicar que ya pasó. El caso con hora pasada activa queda fuera del ejemplo probado. | Conservar el horario registrado y diferenciar «Hora registrada ya pasada» de una hora futura. No calcular dosis ni reprogramar. Probar ambos casos y la igualdad con la hora de referencia. |
| H3 · Media | `lib/core/widgets/lista_agenda.dart:119–141,155–157,175–192` | Las acciones repiten «Editar» y «Eliminar» por tipo. La confirmación muestra el nombre, pero omite la fecha y la hora que sí figuran en la tarjeta. Dos citas de la misma especialidad quedan indistinguibles en el diálogo. El riesgo aumenta al navegar por botones con lector de pantalla. | Incluir nombre y fecha/hora en el diálogo y en el nombre accesible de cada acción, evitando anuncios duplicados. Probar dos citas homónimas y comprobar selección, cancelación y retorno del foco. |
| H4 · Baja | `lib/core/widgets/editor_agenda.dart:63–66,86–91,103–129,153–160`, `test/flujo_test.dart:23–28,45–55,69–76` | Al validar se anuncian errores de fecha, pero el editor no dirige explícitamente el foco al primer campo incorrecto. La prueba desplaza controles con `ensureVisible` y devuelve fecha y hora con `Navigator.pop`. Así no demuestra el recorrido real de los selectores ni la recuperación del foco al 200 %. | Probar envío vacío desde el final, ubicación visible del primer error, recorrido por teclado y selección real en ambos diálogos. Si el campo queda fuera de vista, enfocarlo y desplazarlo. No se afirma que TalkBack haya fallado. |
| H5 · Baja | `lib/features/auth/presentation/login_page.dart:96–114`, `lib/core/utils/validadores.dart:32–40` | El mínimo de ocho caracteres se aplica tanto al registro como al ingreso. Si ya existiera una cuenta válida con una clave más corta, la interfaz impediría autenticarla antes de consultar al repositorio. Se desconoce si existen tales cuentas. | Separar la regla de alta de la de ingreso. Verificar el ingreso con un repositorio simulado que acepte una clave más corta y mantener el mínimo al registrar. |

## Contraste técnico e hipótesis descartadas

| Hipótesis | Evidencia y decisión |
|---|---|
| La interfaz escribe directamente en Firestore. | Descartada para ambos CRUD. Las páginas despachan eventos, los BLoC consumen contratos y `lib/core/data/firestore_agenda.dart:7–34` concentra las operaciones y el flujo ordenado. Los repositorios de citas y medicamentos eligen `fechaHora` y `proximaToma`. El editor y las listas compartidos reducen duplicación. La lógica de escritura casi idéntica de ambos BLoC justifica probar H1 en los dos. |
| El cierre fuerza navegación o deja abierta una ruta privada conocida. | El flujo revisado usa `authStateChanges` en `lib/features/auth/data/auth_firebase_repository.dart:8–11`, traduce errores en 12–32 y conserva al usuario si falla la salida en `lib/features/auth/presentation/sesion_bloc.dart:85–103`. El perfil solo despacha el evento en `lib/features/perfil/presentation/perfil_page.dart:28–34`. `lib/app_router.dart:15–21,29–46,63` actualiza la redirección por sesión y separa la ruta desconocida. |
| Todas las cuentas comparten una agenda. | Descartada en la estructura inspeccionada. `lib/agenda_sesion.dart:12–32` usa `ValueKey(uid)` y mapas por usuario. `lib/core/data/firestore_agenda.dart:7–11` acota las subcolecciones por UID. En `test/flujo_test.dart:113–143` queda un medicamento para comprobar el cambio A → B → A. La cita se borra antes del cambio, por lo que esa prueba no demuestra por sí sola el aislamiento de citas. |
| Las reglas locales permiten escrituras ajenas o alterar la creación. | Descartada por lectura de `firestore.rules:4–23,25–41`. Se exige propietario autenticado, claves permitidas, tipos, texto no vacío, estados válidos, frecuencia entera 8/12/24 y hora de actualización del servidor. La creación usa la hora de la solicitud y la edición preserva la original. Las rutas restantes se deniegan, incluido el documento padre sin permiso explícito. `lib/features/citas/data/cita_dto.dart:13–20` y `lib/features/medicamentos/data/medicamento_dto.dart:14–25` omiten la creación al editar. No se verificó el despliegue. |
| El tablero conserva citas completadas o requiere una colección adicional. | Descartada. `lib/features/tablero/domain/resumen_tablero.dart:21–43` exige fecha estrictamente futura y estado programado. `lib/features/tablero/presentation/tablero_page.dart:18–41` observa ambos BLoC y recalcula cada minuto. Puede haber un desfase de hasta aproximadamente un minuto al pasar la hora sin cambios de datos. |
| El menú ampliado solo muestra iconos o carece de foco comprobable. | Descartada en el caso ensayado. `lib/home_shell.dart:25–28,47–62,83–124` cambia a dos filas, muestra «Medicina» y conserva «Medicamentos» como etiqueta semántica. `test/accesibilidad_test.dart:38–83` comprueba nombre, acción, selección y foco con Tab en los cuatro destinos a 320 × 640 al 200 %. Las líneas 10–36 comprueban siete pares de color en cuatro temas con umbral 4,5:1. |

## Limitaciones y conclusión

La revisión cubre el código local y pruebas con datos ficticios. Quedan fuera la compilación Android, la persistencia de una sesión real al reiniciar, una ejecución de reglas con dos identidades, las reglas publicadas y el recorrido físico con TalkBack. La comprobación de colores por pares no mide todas las combinaciones visuales. Ninguna afirmación del README sobre ensayos anteriores se contabilizó como ejecución propia.

La arquitectura y el aislamiento por UID tienen respaldo en el código. Para cerrar la revisión crítica de C6, priorizaría H1, comprobaría H2 con un reloj fijo y verificaría H3 con registros repetidos. Para cada decisión conviene conservar el escenario, el resultado antes y después y la razón para aceptar o descartar el cambio. Este informe no atribuye al estudiante correcciones ni verificaciones que no se realizaron.

## Prompt recibido

Se normalizaron los escapes de Markdown y los saltos de línea.

```text
Realiza una segunda opinión independiente para el criterio C6
de la evaluación de Desarrollo de Software II.

RUTA DEL PROYECTO:
PROYECTO\salud_digital_epl\

RUTA DE LA RÚBRICA Y CONSIGNA:
PROYECTO\referencias\

Tu trabajo es revisar críticamente el proyecto Flutter.

1. Lee AGENTS.md, README.md, pubspec.yaml, docs/PLAN.md
   y docs/DISENO.md.
2. Consulta la rúbrica y la consigna.
3. Revisa la arquitectura y la calidad del código.
4. Revisa autenticación y aislamiento de datos por usuario.
5. Revisa citas, medicamentos y tablero.
6. Revisa accesibilidad, texto al 200 %, navegación,
   etiquetas semánticas y foco.
7. Revisa las reglas de Firestore.
8. Ejecuta flutter analyze --no-pub y flutter test --no-pub
   si el entorno lo permite.

RESTRICCIONES:
- No modifiques el código ni la documentación existente.
- No consultes REGISTRO_IA.md ni revisiones anteriores.
- No accedas a credenciales ni a google-services.json.
- No modifiques Firebase ni utilices servicios externos.
- No inventes errores ni resultados.
- Trabaja exclusivamente en local.

RESULTADO:
Genera un informe Markdown que incluya:

- Fecha, hora, herramienta y modelo utilizado.
- Prompt recibido.
- Alcance de la revisión.
- Resultados de las pruebas ejecutadas.
- Tabla de hallazgos con severidad alta, media o baja.
- Archivo y línea de cada hallazgo.
- Evidencia y corrección recomendada.
- Hipótesis descartadas y justificación.
- Limitaciones y conclusión general.

Guarda únicamente el informe en:

PROYECTO\Practica_16-12\SEGUNDA_OPINION_C6.md

Al finalizar, indícame la ruta del informe y un resumen
breve de los resultados.
```
