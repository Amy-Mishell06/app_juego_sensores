import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_gravity_ball/sensors/tilt_reading.dart';
import 'package:flutter_gravity_ball/sensors/tilt_sensor_controller.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() {
  test('filters tilt, calibrates neutral, and applies sensitivity', () async {
    final events = StreamController<AccelerometerEvent>(sync: true);
    final readings = <TiltReading>[];
    final sensor = TiltSensorController(
      eventStream: () => events.stream,
      onReading: readings.add,
      onError: (error) => fail('Unexpected sensor error: $error'),
    );
    sensor.start();

    events.add(AccelerometerEvent(-2, 0, 9.8, DateTime.now()));
    expect(readings.last.tilt, Offset.zero);
    expect(sensor.isCalibrated, isTrue);

    events.add(AccelerometerEvent(-3, 0, 9.8, DateTime.now()));
    expect(readings.last.tilt.dx, closeTo(0.255, 0.0001));

    sensor.calibrate();
    expect(readings.last.tilt, Offset.zero);
    events.add(AccelerometerEvent(-3, 0, 9.8, DateTime.now()));
    expect(readings.last.tilt, Offset.zero);

    sensor.setSensitivity(2);
    events.add(AccelerometerEvent(-4, 0, 9.8, DateTime.now()));
    expect(readings.last.tilt.dx, closeTo(0.51, 0.0001));
    expect(readings.last.z, 9.8);

    await sensor.dispose();
    await events.close();
  });

  test('pause buffers sensor events and resume processes them', () async {
    final events = StreamController<AccelerometerEvent>(sync: true);
    final readings = <TiltReading>[];
    final sensor = TiltSensorController(
      eventStream: () => events.stream,
      onReading: readings.add,
      onError: (error) => fail('Unexpected sensor error: $error'),
    )..start();

    events.add(AccelerometerEvent(0, 0, 9.8, DateTime.now()));
    sensor.pause();
    events.add(AccelerometerEvent(-1, 0, 9.8, DateTime.now()));
    expect(readings, hasLength(1));

    sensor.resume();
    await Future<void>.delayed(Duration.zero);
    expect(readings, hasLength(2));
    expect(readings.last.tilt.dx, closeTo(0.255, 0.0001));

    await sensor.dispose();
    await events.close();
  });

  test('dispose cancels the subscription and prevents restarting', () async {
    var cancelled = false;
    final events = StreamController<AccelerometerEvent>(
      sync: true,
      onCancel: () => cancelled = true,
    );
    final sensor = TiltSensorController(
      eventStream: () => events.stream,
      onReading: (_) {},
      onError: (error) => fail('Unexpected sensor error: $error'),
    )..start();

    await sensor.dispose();
    expect(cancelled, isTrue);
    await expectLater(() => sensor.start(), throwsStateError);
    await events.close();
  });
}
