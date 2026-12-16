# ADR 001 · Una agenda por sesión

Decisión implementada en la práctica y documentada el 16/12/2026.

## Problema

Al cambiar de cuenta, el tablero y las listas deben dejar de mostrar datos de la sesión anterior. Mantener copias de los mismos registros en cada pantalla exigiría sincronizarlas después de cada edición.

## Decisión

AgendaSesion abre CitasBloc y MedicamentosBloc dentro de ShellRoute con ValueKey(uid). Cada BLoC observa un repositorio de su usuario. ResumenTablero calcula el resultado con esas listas en el dominio. Se descartó guardar un documento adicional de resumen, que exigiría otra escritura y podría quedar desactualizado.

## Consecuencias y verificación

Cambiar de usuario recrea las suscripciones. Cada cálculo recorre ambas listas una vez y depende de los datos disponibles. La memoria sirve para ensayos de una sesión de aplicación. La privacidad remota depende además de firestore.rules. flujo_test.dart alterna cuentas y comprueba que el medicamento solo aparece en la original. resumen_tablero_test.dart comprueba la selección temporal.
