# Gravity Ball

Juego movil desarrollado con Flutter y Dart. El jugador inclina el dispositivo
para mover una bola, recolectar objetivos verdes y evitar obstaculos rojos.

## Funcionalidades

- Control fisico con el acelerometro de `sensors_plus`.
- Control manual por botones para emulador o dispositivos sin sensor.
- Sistema de vidas, puntuacion y niveles progresivos.
- Mayor aceleracion y menor amortiguacion al subir de nivel.
- Pausa al pasar la aplicacion a segundo plano.
- Cancelacion de suscripciones y del ticker al destruir la interfaz.

## Ejecutar

```powershell
flutter pub get
flutter run
```

En emulador, activa **Control manual** y usa los botones direccionales.
En un dispositivo fisico, desactiva el control manual e inclina el telefono.

## Verificar

```powershell
flutter analyze
flutter test
```

## Generar APK

```powershell
flutter build apk --release
```

El APK se genera en `build/app/outputs/flutter-apk/app-release.apk`.
