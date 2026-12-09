# Gravity Ball

Gravity Ball es un videojuego móvil en Flutter donde se inclina el teléfono
para guiar una bola por un tablero, recoger objetivos verdes y esquivar
obstáculos rojos.

## 1. Descripción y objetivo

El objetivo es recoger objetivos, sumar puntos y sobrevivir hasta completar
cinco niveles. Cada objetivo verde suma 10 puntos; al alcanzar 150 puntos se
gana la partida. Se comienza con tres vidas. Cada choque consume una vida, a
menos que haya un escudo disponible; perder todas las vidas termina la partida.

Al alcanzar cada nuevo nivel puede aparecer un escudo morado. Recogerlo añade
una carga (hasta un máximo de dos), y cada carga absorbe una colisión. Los
niveles aumentan gradualmente la aceleración y reducen la amortiguación. El
récord se guarda localmente y se conserva entre partidas.

Frente al proyecto base, esta versión añade niveles y dificultad progresiva,
escudos coleccionables, reglas explícitas de victoria y derrota, récord
persistente, calibración y sensibilidad ajustable, diagnóstico del sensor,
controles manuales, un halo que alerta de obstáculos cercanos, una estela de
partículas al moverse, animaciones y respuesta háptica. La partida también se
pausa al enviar la aplicación a segundo plano.

## 2. Sensor y control

El control principal utiliza el acelerómetro mediante
[`sensors_plus`](https://pub.dev/packages/sensors_plus). No se utiliza
giroscopio: la lectura Z se muestra únicamente como dato de diagnóstico.

1. `TiltSensorController` escucha `accelerometerEventStream` con el intervalo
   de juego. Convierte X/Y a inclinación con `Offset(-x, y)` y conserva Z para
   mostrarlo en pantalla.
2. La primera lectura establece automáticamente el punto neutro. El botón
   **Calibrar sensor** o **Calibrar punto neutro** lo vuelve a fijar según la
   posición actual del teléfono.
3. La entrada dentro de una zona muerta de `0.15 m/s²` se anula; fuera de ella
   se resta ese umbral a su magnitud. Después se aplica un filtro low-pass:
   70 % de la lectura filtrada anterior y 30 % de la nueva.
4. El control de sensibilidad permite ajustar la señal entre `0.5×` y `2×`.
   La inclinación filtrada alimenta la aceleración de la bola; el nivel modifica
   la aceleración base y la amortiguación.

Activa **Diagnóstico del sensor** para ver X/Y/Z, el estado de calibración y el
ajuste de sensibilidad. Si el sensor no está disponible, la aplicación activa
el modo manual. También se puede activar **Control manual** y mover la bola con
los botones direccionales.

## 3. Arquitectura y ciclo de vida

- `lib/main.dart`: inicializa Flutter, fija orientación vertical y crea la app.
- `lib/models/`: estados de partida, configuración, niveles, sensores y
  obstáculos.
- `lib/sensors/`: captura del acelerómetro, filtrado, calibración y
  `TiltReading`.
- `lib/game/`: física, colisiones, puntuación, escudos, progresión y reglas de
  victoria/derrota.
- `lib/data/high_score_store.dart`: lectura y escritura secuencial del récord
  con `shared_preferences`.
- `lib/screens/`: pantalla de juego, HUD, entradas de sensor y transición de
  estados.
- `lib/widgets/`: tablero, HUD, controles y panel de diagnóstico.

Los estados de partida son `menu`, `playing`, `paused`, `gameOver` y `victory`.
La pantalla dirige las transiciones y el motor de juego aplica las reglas. Un
`Ticker` avanza la física solo mientras se juega. Al pasar a segundo plano se
pausan la partida y la suscripción al sensor; al volver, se reanudan si la
partida estaba activa. Al destruir la pantalla se cancelan la suscripción y los
tickers.

## 4. Instalación, ejecución y pruebas

Requisitos: Flutter instalado y configurado con `flutter doctor`, y un
dispositivo Android/iOS o emulador. El proyecto se verificó con Flutter 3.50.1
y Dart 3.14.

Desde la raíz del proyecto:

```powershell
flutter pub get
flutter devices
flutter run
```

En un teléfono, inicia una partida e inclina el dispositivo; usa **Calibrar
sensor** si necesitas restablecer la posición neutra. En un emulador, activa
**Control manual** y usa las flechas. El juego se configura en orientación
vertical.

Para comprobar el proyecto:

```powershell
flutter analyze
flutter test
```

Para generar un APK:

```powershell
flutter build apk --release
```

El archivo se genera en `build/app/outputs/flutter-apk/app-release.apk`.

### Configuración Android

- Nombre mostrado: **Gravity Ball**.
- `applicationId`: `ec.edu.taller.flutter_gravity_ball`.
- La actividad y Flutter fijan la orientación vertical.
- No se declara un permiso Android de sensores: el acelerómetro se consulta
  mediante la API del sistema y no requiere permiso de ejecución. La app tampoco
  solicita permisos adicionales.

La APK release de este taller está firmada con la clave de depuración para
facilitar pruebas. Antes de distribuirla públicamente, configura una clave de
firma de release propia.

### Instalar y probar en Android físico

**Con ADB**

1. Activa las opciones de desarrollador y la depuración USB en el teléfono,
   conéctalo y acepta el diálogo de autorización.
2. Desde la raíz del proyecto, confirma que ADB ve el dispositivo e instala o
   actualiza la aplicación:

   ```powershell
   adb devices
   adb install -r build\app\outputs\flutter-apk\app-release.apk
   ```

3. Abre **Gravity Ball** desde el launcher.

**Por transferencia directa**

1. Copia `build/app/outputs/flutter-apk/app-release.apk` al teléfono, por
   ejemplo a la carpeta `Download`.
2. Ábrelo desde el administrador de archivos y confirma la instalación. Si
   Android lo solicita, permite temporalmente a esa aplicación instalar APKs
   desconocidas; vuelve a desactivar ese permiso después de instalar.

**Comprobación rápida en el teléfono**

- Inclina el teléfono y confirma que la bola responde.
- Abre **Diagnóstico del sensor**, observa X/Y/Z y prueba la calibración y el
  control de sensibilidad.
- Recoge objetivos y un escudo morado; comprueba el puntaje, nivel y cargas.
- Colisiona con y sin escudo para revisar vidas y respuesta háptica.
- Envía la app a segundo plano y vuelve para comprobar la pausa/reanudación.
- Termina una partida y confirma el resultado y el récord.

### Grabar el video demostrativo

Usa **Grabación de pantalla** desde los ajustes rápidos de Android. Antes de
grabar, activa «No molestar» y prepara una partida nueva. En un clip breve:

1. Muestra Gravity Ball y el modo de control por inclinación.
2. Inclina el teléfono para mover la bola y recoger un objetivo.
3. Enseña el HUD y el panel de diagnóstico/calibración.
4. Recoge un escudo y muestra una colisión absorbida, el feedback visual y la
   respuesta háptica en el dispositivo.
5. Muestra la pausa/reanudación y, si el tiempo lo permite, una pantalla de
   victoria o game over.

Mantén la grabación en orientación vertical, evita mostrar notificaciones o
información personal y revisa que el video se haya guardado antes de compartirlo.

## 5. Capturas de pantalla

Añade aquí capturas tomadas en un teléfono o emulador. Guarda las imágenes en
`screenshots/` y reemplaza los marcadores por las rutas correspondientes.

| Pantalla | Captura |
| --- | --- |
| Inicio y controles | Pendiente: `screenshots/inicio.png` |
| Partida: HUD, nivel y sensor | Pendiente: `screenshots/partida.png` |
| Diagnóstico y calibración | Pendiente: `screenshots/sensor.png` |
| Pausa, victoria o game over | Pendiente: `screenshots/resultado.png` |
