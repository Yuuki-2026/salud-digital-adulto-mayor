# Diseño de la práctica
La pantalla envía eventos al BLoC. El repositorio convierte los cambios de Firebase Auth en Usuario o ausencia de sesión. Solo ese flujo abre las rutas privadas. La simulación en memoria dura hasta cerrar la aplicación.

|Estado|Entrada|Destino|
|---|---|---|
|Verificando|Ruta conocida|Inicio temporal|
|Sin usuario, operación de acceso o error de acceso|Ruta conocida|Acceso|
|Con usuario|Inicio o acceso|Tablero|
|Con usuario|Sección privada|Misma sección|
|Cualquiera|Desconocida|Página de error|

Al salir, el perfil solicita el cierre y el router responde al cambio. Si el cierre falla se mantiene el usuario y se permite reintentar. AgendaSesion usa ValueKey(uid) para renovar los BLoC al cambiar de usuario. El repositorio de memoria de cada cuenta permanece disponible hasta que se destruye la app.

## Datos y actualizaciones

|Ruta bajo usuarios/{uid}|Campos de negocio|Orden|
|---|---|---|
|citas/{id}|especialidad de 1 a 80 caracteres, fechaHora, nota opcional, estado programada o completada|fechaHora|
|medicamentos/{id}|nombre de 1 a 80 caracteres, dosis de 1 a 40, proximaToma, frecuenciaHoras de 8, 12 o 24, activo booleano|proximaToma|

Los DTO convierten DateTime y Timestamp. Al crear se envían creadoEn y actualizadoEn con hora del servidor. Las ediciones omiten creadoEn y renuevan actualizadoEn. Las reglas exigen propietario autenticado, campos permitidos y tipos válidos. Rechazan cambios a creadoEn, UID ajeno y rutas fuera del modelo.

Al cargar, cada BLoC escucha watch(). En Firestore, snapshots() entrega documentos ordenados. El BLoC diferencia carga, error y lista recibida. La vista distingue una lista vacía y permite reintentar. Durante una escritura se evita enviar otra operación simultánea. El cierre cancela la suscripción.

## Resumen y accesibilidad

ResumenTablero recorre las dos listas. Cuenta citas programadas estrictamente posteriores al instante de referencia y elige la más cercana. Entre medicamentos activos elige la menor proximaToma registrada, incluso si ya pasó. No calcula nuevas dosis ni reprograma tomas. La prueba de flujo usa anchos de 390 y 320 puntos con escalas de 100 % y 200 %. El menú ampliado ofrece cuatro botones con nombre, acción y selección accesibles. La prueba de flujo comprueba áreas táctiles y etiquetas en el acceso a las secciones, formularios, listas, confirmación y perfil. El alcance del ensayo con lector de pantalla se describe en evidencias/VERIFICACION.md.

El editor espera la confirmación de su operación y conserva el borrador en pantalla si falla. El tablero distingue una hora pasada de una futura.
