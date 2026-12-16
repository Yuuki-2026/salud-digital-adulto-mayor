# Registro de práctica · 15 de diciembre de 2026

| Solicitud resumida | Herramienta | Resultado | Verificación y decisión |
|---|---|---|---|
| Revisar documentos y conectar el kit con un proyecto propio | Codex | Proyecto de práctica, registro Android, autenticación, Firestore en producción | El estudiante autorizó la organización y las condiciones. Se comprobó la coincidencia del paquete y del proyecto. |
| Verificar Flutter y empezar el desarrollo según la guía | Codex | Plan, diseño, acceso, perfil, rutas, lógica de resumen y pruebas | El agente utilizó una copia local de Flutter 3.41.2 tras detectar la actualización incompleta. Ver docs/evidencias. Pendiente de revisión y decisión del estudiante. |

## Incidencias y correcciones
- La instalación global mezclaba versiones. Se aisló la compilación sin cambiar las dependencias fijadas en pubspec.lock.
- Cinco avisos de estilo motivaron ajustes de llaves y orden de parámetros.
- Las pruebas originales esperaban pantallas provisionales. Se conservaron las comprobaciones de arranque, rutas y recuperación de errores con los destinos reales del primer avance.

La segunda opinión del 16/12 se documenta en C6.
La compilación mostró una incompatibilidad con Kotlin 2.2.20. Se verificó la corrección en Kotlin 2.4.0 y Java 17 antes de aplicarla al kit. Se incorporaron modelos, cálculo del resumen y prueba de conexión sin escritura. Resultado en docs/evidencias/00_entorno.txt.


## Continuación · Codex, 16/12/2026

Se resumen las solicitudes y se desglosan las tareas del respaldo. Las filas describen acciones de trabajo, no conversaciones independientes ni una transcripción de la evaluación.

|Origen y objetivo|Salida del agente|Comprobación y decisión técnica|
|---|---|---|
|Respaldo del 15 · completar agendas|Formularios, listas, DTO y repositorios|agenda_test.dart y flujo_test.dart cubren operaciones en memoria. Mantener pendiente la nube.|
|Respaldo del 15 · revisar el tablero|Resumen de citas y medicamentos|Contrastar con resumen_tablero_test.dart. Conservar el cálculo en dominio.|
|Respaldo del 15 · revisar texto ampliado|Desplazamiento hasta los controles y el resumen|flujo_test.dart usa ensureVisible y desplazamiento de lista al 200 %.|
|Respaldo del 15 · capturas legibles|Carga de Roboto y Material Icons|capturas_test.dart y siete imágenes previas. Identificarlas como widgets.|
|Respaldo del 15 · validar permisos|Ensayo local de reglas|reglas.txt conserva 32 casos. No extrapolar a producción.|
|16 · leer la carpeta y retomar pendientes|Contraste del respaldo con consigna, guía y rúbrica|El README describía el kit inicial. Actualizarlo de acuerdo con lib y test.|
|16 · resolver el fallo registrado|Retirar importación sin uso y liberar SemanticsHandle en finally|El cierre diferido de la propuesta anterior dejaba el recurso vivo al terminar el widget test. Ver analyze.txt y test.txt.|
|16 · usar el emulador del SDK de D|Configuración de Emulador_D para DEMO|Contrastar la ejecución con VERIFICACION.md.|
|16 · mantener todo local y facilitar la limpieza|Copia temporal del SDK y de la compilación|Conservar el lock original y excluir generados de la entrega.|

La segunda opinión del 16/12 se documenta en C6.

## Ensayo de Android del 16/12/2026

Solicitud del estudiante de probar localmente registro, citas, medicamentos y tablero. Codex interactuó por ADB con Emulador_D y contrastó las listas con el resumen antes y después de las ediciones. También verificó salida, reingreso, cancelación y borrado. Se conservan 22 capturas en docs/evidencias/flujo_android. El ensayo se mantuvo en DEMO y no acredita persistencia remota.


## Firebase · 16/12/2026

|Solicitud|Intervención de Codex|Resultado y decisión|
|---|---|---|
|Continuar con el JSON descargado|Cotejar proyecto, aplicación y paquete. Copiar el archivo en android/app.|Configuración verificada y excluida del paquete.|
|Publicar reglas de propietario y probar el flujo con datos ficticios|La CLI no tenía sesión. Se utilizó la consola del proyecto de práctica y se verificó la versión publicada.|Las dos cuentas de prueba permitieron contrastar permisos y rechazos en ambas colecciones. Ver docs/evidencias/nube/pruebas.txt.|
|Dejar el video para el final|Actualizar las evidencias, el guion y el paquete tras la prueba de Android.|El video y la revisión del estudiante quedan pendientes.|


## C6 · Segunda opinión independiente

El 16/12/2026, de 11:28 a 11:33 (Lima), el estudiante obtuvo una segunda revisión con Codex GPT-6 en otro chat. Se pidió contrastar el diseño, aislamiento, flujo, accesibilidad y reglas sin consultar esta bitácora. El [informe y prompt](docs/evidencias/SEGUNDA_OPINION_C6.md) documenta 0 hallazgos altos, 3 medios y 2 bajos. Las líneas corresponden a la versión anterior.

|Caso|Decisión técnica del agente y motivo|Verificación posterior|
|---|---|---|
|H1 · Media|Mantener abierto el editor hasta recibir la respuesta del BLoC. Un error conserva el borrador y permite reintentar. Si se pierde la lectura, se solicita recargar.|Ambos formularios retienen campos al fallar. Un repositorio simulado falla y luego crea una única cita.|
|H2 · Media|Identificar el horario registrado ya pasado para evitar presentarlo como futuro. Conservar el mínimo activo sin alterar tomas.|Reloj fijo con hora anterior, igual y posterior en resumen_tablero_test.dart.|
|H3 · Media|Añadir nombre y fecha con hora al lector y a la confirmación para distinguir homónimos.|Dos citas de igual nombre, selección por hora y cancelación.|
|H4 · Baja|Enfocar y desplazar al primer error para facilitar la corrección.|Envío con nombre vacío en ambos editores al 200 %. Queda la comprobación manual completa con TalkBack y selectores.|
|H5 · Baja|Exigir ocho caracteres al crear cuenta y clave no vacía al acceder. Una cuenta previa podría tener una clave más corta.|Validadores probados por separado. No se comprobó una cuenta antigua de Firebase.|

El agente corrigió también el desplazamiento de la prueba de reintento porque pulsaba fuera de pantalla y un aviso de estilo en el editor. La revisión externa obtuvo 20 pruebas antes de los cambios. Tras los ajustes, flutter analyze --no-pub quedó sin observaciones y flutter test --no-pub -r expanded aprobó 26 pruebas. Ver docs/evidencias/analyze_c6.txt y test_c6.txt. Ambas ejecuciones de C6 usaron Flutter 3.47.2 y siete versiones distintas en copias aisladas. El entorno académico inicial fue Flutter 3.41.2. No se repitieron las pruebas en la nube ni se modificaron las reglas.
