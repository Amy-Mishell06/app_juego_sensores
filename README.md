# Gravity Ball · Flutter
Adaptación del juego Kotlin a Dart y Flutter. Acelerómetro, obstáculos, objetivos, puntos, tres vidas, rebotes y respuesta háptica. Incluye control manual para emulador.

## Preparación (una sola vez)
Requiere Flutter estable, Android Studio con plugins Flutter/Dart, Android SDK y licencias aceptadas (`flutter doctor -v`, `flutter doctor --android-licenses`).
Descomprime y abre una terminal en esta carpeta. Ejecuta `bash preparar.sh` en macOS/Linux o `preparar.bat` en Windows. Esto genera los archivos Android y Gradle usando tu SDK instalado. No uses `--overwrite`. Si se genera `test/widget_test.dart`, elimínalo: corresponde a la plantilla de contador, no al juego.
Abre la carpeta raíz en Android Studio (no la subcarpeta android).

## Probar
Activa opciones de desarrollador y depuración USB en el celular, conecta y acepta la autorización.
```sh
flutter devices
flutter run
flutter analyze
flutter test test/game_test.dart
flutter build apk --debug
```
APK: `build/app/outputs/flutter-apk/app-debug.apk`. Instala con `flutter install --debug` o copia el APK al teléfono y autoriza la instalación desde esa fuente.

## Arquitectura
- `lib/main.dart`: interfaz, ciclo de vida, suscripción al acelerómetro, ticker y dibujo Canvas.
- `lib/game.dart`: física, colisiones, puntaje, vidas y objetivos.
- `test/game_test.dart`: pruebas de lógica.

El acelerómetro incluye la gravedad; se usa su proyección en X/Y para controlar el juego en vertical. El ticker desacopla el movimiento de la frecuencia del sensor. No requiere permiso de sensor a la frecuencia utilizada. La respuesta háptica depende del dispositivo.

## Estado de validación
El entorno de generación no dispone de Flutter ni Android SDK. No se ha ejecutado la compilación ni las pruebas. Los scripts generan la plataforma Android con la versión local de Flutter; no se distribuye un APK precompilado.
