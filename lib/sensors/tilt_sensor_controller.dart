import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../models/sensor_settings.dart';
import 'tilt_reading.dart';

class TiltSensorController {
  final ValueChanged<TiltReading> onReading;
  final ValueChanged<Object> onError;
  final SensorSettings settings;
  final Stream<AccelerometerEvent> Function() _eventStream;

  StreamSubscription<AccelerometerEvent>? _subscription;
  Offset _baseline = Offset.zero;
  Offset _filtered = Offset.zero;
  Offset _latestRaw = Offset.zero;
  double _latestZ = 0;
  double _sensitivity;
  bool _hasReading = false;
  bool _isCalibrated = false;
  bool _isDisposed = false;

  double get sensitivity => _sensitivity;
  bool get hasReading => _hasReading;
  bool get isCalibrated => _isCalibrated;

  static const double minimumSensitivity = 0.5;
  static const double maximumSensitivity = 2.0;

  TiltSensorController({
    required this.onReading,
    required this.onError,
    this.settings = const SensorSettings(),
    Stream<AccelerometerEvent> Function()? eventStream,
  })  : _eventStream = eventStream ??
            (() => accelerometerEventStream(
                  samplingPeriod: SensorInterval.gameInterval,
                )),
        _sensitivity = settings.sensitivity {
    if (_sensitivity < minimumSensitivity ||
        _sensitivity > maximumSensitivity ||
        !_sensitivity.isFinite) {
      throw ArgumentError.value(
        _sensitivity,
        'settings.sensitivity',
        'must be between $minimumSensitivity and $maximumSensitivity',
      );
    }
  }

  void start() {
    if (_isDisposed) throw StateError('Cannot start a disposed sensor.');
    if (_subscription != null) return;
    _subscription = _eventStream().listen(
      _handleEvent,
      onError: (Object error) {
        if (!_isDisposed) onError(error);
      },
    );
  }

  void _handleEvent(AccelerometerEvent event) {
    processSample(Offset(-event.x, event.y), event.z);
  }

  void processSample(Offset rawTilt, double z) {
    if (_isDisposed) return;
    _latestRaw = rawTilt;
    _latestZ = z;
    if (!_hasReading) {
      _baseline = rawTilt;
      _isCalibrated = true;
      _hasReading = true;
      onReading(TiltReading(tilt: Offset.zero, z: z));
      return;
    }
    _hasReading = true;
    final delta = rawTilt - _baseline;
    final magnitude = delta.distance;
    final deadZone = settings.deadZone;
    final adjusted = magnitude <= deadZone
        ? Offset.zero
        : delta * ((magnitude - deadZone) / magnitude);
    final next = adjusted * _sensitivity;
    _filtered = Offset(
      _filtered.dx * (1 - settings.smoothing) + next.dx * settings.smoothing,
      _filtered.dy * (1 - settings.smoothing) + next.dy * settings.smoothing,
    );
    onReading(TiltReading(tilt: _filtered, z: _latestZ));
  }

  void calibrate() {
    if (_isDisposed) {
      throw StateError('Cannot calibrate a disposed sensor.');
    }
    if (!_hasReading) {
      throw StateError('No sensor reading available to calibrate.');
    }
    _baseline = _latestRaw;
    _filtered = Offset.zero;
    _isCalibrated = true;
    onReading(TiltReading(tilt: Offset.zero, z: _latestZ));
  }

  void setSensitivity(double value) {
    if (_isDisposed) throw StateError('Cannot configure a disposed sensor.');
    if (!value.isFinite ||
        value < minimumSensitivity ||
        value > maximumSensitivity) {
      throw ArgumentError.value(
        value,
        'value',
        'must be between $minimumSensitivity and $maximumSensitivity',
      );
    }
    _sensitivity = value;
  }

  void pause() => _subscription?.pause();

  void resume() {
    if (_subscription?.isPaused ?? false) {
      _subscription?.resume();
    }
  }

  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;
    await _subscription?.cancel();
    _subscription = null;
  }
}
