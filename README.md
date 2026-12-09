# Gravity Ball

## Diagnostico inicial del proyecto

- **Base conservada:** proyecto Flutter/Dart con motor independiente
  `lib/game.dart`, interfaz en `lib/main.dart`, pruebas unitarias y widget,
  soporte Android e iOS y control de orientacion vertical en la entrada.
- **Dependencias:** Flutter SDK con Dart 3.14, `sensors_plus` para acelerometro
  y persistencia local con `shared_preferences`; `material_ui` esta disponible
  para la interfaz y no existen assets locales.
- **Configuracion Android:** aplicacion Android identificada por el paquete
  `ec.edu.taller.flutter_gravity_ball`, orientacion preferida en retrato y
  arquitectura Flutter moderna.
- **Ya disponible:** movimiento por inclinacion, fallback manual, vidas,
  puntuacion, objetivos, obstaculos, ciclo de vida y estructura de pruebas.
- **Pendiente de profundidad:** separar mejor el ciclo de renderizado y controles,
  ampliar pruebas de niveles y colisiones, pulir experiencia visual y documentar
  la instalacion y ejecucion en dispositivos fisicos.
- **Estrategia:** conservar el motor de juego y los patrones existentes;
  refactorizar solo interfaces o responsabilidades acopladas que requieran una
  funcionalidad verificable nueva.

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
