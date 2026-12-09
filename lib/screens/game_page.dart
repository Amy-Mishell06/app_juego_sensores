import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../data/high_score_store.dart';
import '../game/gravity_game.dart';
import '../models/game_phase.dart';
import '../sensors/tilt_reading.dart';
import '../sensors/tilt_sensor_controller.dart';
import '../widgets/directional_controls.dart';
import '../widgets/game_board.dart';
import '../widgets/game_hud.dart';
import '../widgets/sensor_debug_panel.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final GravityGame game = GravityGame();
  final HighScoreStore _highScoreStore = HighScoreStore();
  final ValueNotifier<TiltReading> _sensorReading =
      ValueNotifier(const TiltReading(tilt: Offset.zero, z: 0));
  late final Ticker _ticker;
  late final AnimationController _feedbackController;
  late final TiltSensorController _sensor;
  Offset _tilt = Offset.zero;
  double _tiltZ = 0;
  Duration? _lastFrame;
  bool _manual = false;
  bool _sensorError = false;
  bool _showSensorDebug = false;
  bool _isDisposing = false;
  bool _foreground = true;
  bool _pausedByLifecycle = false;
  int _bestScore = 0;
  String? _recordError;
  Color _feedbackColor = Colors.transparent;
  bool _shakeBoard = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker(_tick)..start();
    _feedbackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    unawaited(_loadBestScore());
    _sensor = TiltSensorController(
      onReading: _onSensorReading,
      onError: _onSensorError,
    )..start();
  }

  void _onSensorReading(TiltReading reading) {
    if (_isDisposing) return;
    _sensorReading.value = reading;
    if (!_manual) {
      _tilt = reading.tilt;
      _tiltZ = reading.z;
    }
  }

  void _onSensorError(Object error) {
    if (_isDisposing || !mounted) return;
    setState(() {
      _sensorError = true;
      _manual = true;
      _tilt = Offset.zero;
      _tiltZ = 0;
    });
  }

  Future<void> _loadBestScore() async {
    try {
      final savedScore = await _highScoreStore.load();
      if (!mounted) return;
      setState(() {
        if (savedScore > _bestScore) _bestScore = savedScore;
      });
      if (_bestScore > savedScore) {
        await _highScoreStore.saveIfHigher(_bestScore);
      }
    } on Exception catch (error) {
      _showRecordError(error);
    }
  }

  Future<void> _saveBestScore(int score) async {
    try {
      await _highScoreStore.saveIfHigher(score);
      if (mounted && _recordError != null) {
        setState(() => _recordError = null);
      }
    } on Exception catch (error) {
      _showRecordError(error);
    }
  }

  void _showRecordError(Exception error) {
    if (!mounted) return;
    setState(() => _recordError = error.toString());
  }

  void _tick(Duration now) {
    final dt = _lastFrame == null
        ? 0.0
        : ((now - _lastFrame!).inMicroseconds / 1000000)
            .clamp(0.0, .035)
            .toDouble();
    _lastFrame = now;
    if (!_foreground || game.phase != GamePhase.playing) return;
    final event = game.step(_tilt, dt);
    if (game.score > _bestScore) {
      _bestScore = game.score;
      unawaited(_saveBestScore(_bestScore));
    }
    if (event != 0) _playFeedback(event);
    if (mounted) setState(() {});
  }

  void _playFeedback(int event) {
    _feedbackColor = switch (event) {
      1 => Colors.greenAccent,
      2 || -2 => Colors.deepPurpleAccent,
      -1 => Colors.redAccent,
      _ => Colors.transparent,
    };
    _shakeBoard = event == -1 || event == -2;
    _feedbackController.forward(from: 0);

    switch (event) {
      case 1:
        HapticFeedback.selectionClick();
        break;
      case 2:
        HapticFeedback.mediumImpact();
        break;
      case -1:
        HapticFeedback.heavyImpact();
        break;
      case -2:
        HapticFeedback.lightImpact();
        break;
      default:
        break;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (kIsWeb && state == AppLifecycleState.inactive) return;

    _foreground = state == AppLifecycleState.resumed;
    if (!_foreground) {
      _pausedByLifecycle = game.phase == GamePhase.playing;
      if (_pausedByLifecycle) game.pause();
      _sensor.pause();
      _tilt = Offset.zero;
      _tiltZ = 0;
    } else {
      _sensor.resume();
      _lastFrame = null;
      if (_pausedByLifecycle) game.resume();
      _pausedByLifecycle = false;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _isDisposing = true;
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_sensor.dispose());
    _sensorReading.dispose();
    _feedbackController.dispose();
    _ticker.dispose();
    super.dispose();
  }

  void _activateGame() {
    setState(() {
      switch (game.phase) {
        case GamePhase.menu:
          game.start();
          break;
        case GamePhase.paused:
          game.resume();
          break;
        case GamePhase.gameOver:
        case GamePhase.victory:
          game.reset(game.size);
          game.start();
          break;
        case GamePhase.playing:
          break;
      }
    });
  }

  void _togglePause() {
    setState(() {
      if (game.phase == GamePhase.playing) {
        game.pause();
      } else if (game.phase == GamePhase.paused) {
        game.resume();
      }
    });
  }

  Widget _phaseOverlay() {
    final (title, message, action) = switch (game.phase) {
      GamePhase.menu => (
          'Gravity Ball',
          'Inclina el celular: recoge los objetivos verdes, evita los obstáculos rojos y toma los escudos morados para bloquear una colisión.',
          'Jugar / continuar',
        ),
      GamePhase.paused => (
          'Partida pausada',
          'Tu progreso se conserva.',
          'Continuar',
        ),
      GamePhase.gameOver => (
          'Juego terminado',
          'Puntaje final: ${game.score}',
          'Jugar de nuevo',
        ),
      GamePhase.victory => (
          '¡Victoria!',
          'Completaste el nivel ${game.settings.victoryLevel}. Puntaje: ${game.score}',
          'Jugar de nuevo',
        ),
      GamePhase.playing => ('', '', ''),
    };
    if (game.phase == GamePhase.playing) return const SizedBox.shrink();
    return Center(
      child: SingleChildScrollView(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 12),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(onPressed: _activateGame, child: Text(action)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _animatedPhaseOverlay() => IgnorePointer(
        ignoring: game.phase == GamePhase.playing,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1).animate(animation),
              child: child,
            ),
          ),
          child: KeyedSubtree(
            key: ValueKey<GamePhase>(game.phase),
            child: _phaseOverlay(),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Gravity Ball'),
          actions: [
            if (game.phase == GamePhase.playing ||
                game.phase == GamePhase.paused)
              IconButton(
                tooltip:
                    game.phase == GamePhase.playing ? 'Pausar' : 'Reanudar',
                onPressed: _togglePause,
                icon: Icon(game.phase == GamePhase.playing
                    ? Icons.pause
                    : Icons.play_arrow),
              ),
            if (!_manual && !_sensorError)
              IconButton(
                tooltip: 'Calibrar sensor',
                onPressed: _sensor.hasReading ? _sensor.calibrate : null,
                icon: const Icon(Icons.center_focus_strong),
              ),
            IconButton(
              tooltip: 'Reiniciar',
              onPressed: () => setState(() => game.reset(game.size)),
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              GameHud(
                game: game,
                bestScore: _bestScore,
                sensorStatus: _sensorError
                    ? 'Sin sensor'
                    : _manual
                        ? 'Control manual'
                        : 'Acelerómetro',
              ),
              if (_recordError != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Tooltip(
                    message: _recordError!,
                    child: const Text(
                      'No se pudo actualizar el récord',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ),
              SwitchListTile(
                dense: true,
                visualDensity: const VisualDensity(vertical: -3),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                title: Text(_sensorError
                    ? 'Sensor no disponible · control manual'
                    : 'Control manual (emulador)'),
                value: _manual,
                onChanged: (value) => setState(() {
                  _manual = value;
                  _tilt = Offset.zero;
                  _tiltZ = 0;
                }),
              ),
              SwitchListTile(
                dense: true,
                visualDensity: const VisualDensity(vertical: -3),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                title: const Text('Diagnóstico del sensor'),
                value: _showSensorDebug,
                onChanged: (value) => setState(() => _showSensorDebug = value),
              ),
              if (_showSensorDebug)
                SensorDebugPanel(
                  reading: _sensorReading,
                  sensitivity: _sensor.sensitivity,
                  isCalibrated: _sensor.isCalibrated,
                  onCalibrate: _sensor.hasReading ? _sensor.calibrate : null,
                  onSensitivityChanged: (value) => setState(() {
                    _sensor.setSensitivity(value);
                  }),
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final boardSize =
                          Size(constraints.maxWidth, constraints.maxHeight);
                      if (boardSize != game.size) game.resize(boardSize);
                      return AnimatedBuilder(
                        animation: _feedbackController,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              GameBoard(game: game),
                              _animatedPhaseOverlay(),
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: ColoredBox(
                                    color: _feedbackColor.withValues(
                                      alpha: 0.24 *
                                          math.sin(
                                            _feedbackController.value * math.pi,
                                          ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        builder: (context, child) {
                          final progress = _feedbackController.value;
                          final shake = _shakeBoard
                              ? math.sin(progress * math.pi * 10) *
                                  (1 - progress) *
                                  7
                              : 0.0;
                          return Transform.translate(
                            offset: Offset(shake, 0),
                            child: child,
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
              if (_manual)
                DirectionalControls(onTilt: (value) => _tilt = value),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                    'X: ${_tilt.dx.toStringAsFixed(1)}   Y: ${_tilt.dy.toStringAsFixed(1)}   Z: ${_tiltZ.toStringAsFixed(1)} m/s²'),
              ),
            ],
          ),
        ),
      );
}
