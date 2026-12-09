# Gravity Ball

## Diagnostico inicial del proyecto

- **Base original:** proyecto Flutter/Dart con motor independiente en
  `lib/game.dart`, interfaz en `lib/main.dart`, pruebas unitarias y widget,
  soporte Android e iOS y control de orientacion vertical en la entrada. El
  motor, sensores y widgets ya estan organizados en capas en la version actual.
- **Dependencias:** Flutter SDK con Dart 3.14, `sensors_plus` para acelerometro
  y persistencia local con `shared_preferences`; `material_ui` esta disponible
  para la interfaz y no existen assets locales.
- **Configuracion Android:** aplicacion Android identificada por el paquete
  `ec.edu.taller.flutter_gravity_ball`, orientacion preferida en retrato y
  arquitectura Flutter moderna.
- **Ya disponible:** movimiento por inclinacion, fallback manual, vidas,
  puntuacion, objetivos, obstaculos, ciclo de vida y estructura de pruebas.
- **Pendiente en la inspeccion inicial:** ampliar pruebas de niveles y colisiones,
  pulir experiencia visual y documentar instalacion y ejecucion en dispositivos.
- **Estrategia aplicada:** conservar las mecanicas existentes y extraer capas con
  responsabilidades claras; los estados de partida ahora incluyen menu, juego,
  pausa, derrota y victoria.

Juego movil desarrollado con Flutter y Dart. El jugador inclina el dispositivo
para mover una bola, recolectar objetivos verdes y evitar obstaculos rojos.

## Funcionalidades

- Control fisico con el acelerometro de `sensors_plus`.
- Control manual por botones para emulador o dispositivos sin sensor.
- Filtro low-pass, zona muerta y calibracion neutra automatica/iniciada por el jugador.
- Vista diagnostica del acelerometro y sensibilidad ajustable.
- Sistema de vidas, puntuacion y niveles progresivos.
- Récord persistente y power-up de escudo que absorbe una colision.
- Victoria al alcanzar 150 puntos; derrota al perder las tres vidas sin escudo.
- HUD adaptable con estado del sensor, transiciones de menu y feedback háptico/visual.
- Mayor aceleracion y menor amortiguacion al subir de nivel.
- Pausa al pasar la aplicacion a segundo plano.
- Cancelacion de suscripciones y del ticker al destruir la interfaz.

## Arquitectura

- `lib/models/`: estados, configuracion, niveles y obstaculos.
- `lib/sensors/`: lectura del acelerometro, filtro, zona muerta y calibracion.
- `lib/game/`: movimiento, colisiones y reglas de progresion y victoria.
- `lib/screens/`: pantalla de juego y transiciones del ciclo de vida.
- `lib/widgets/`: tablero, HUD y controles direccionales.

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
