import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../sensors/tilt_reading.dart';

class SensorDebugPanel extends StatelessWidget {
  const SensorDebugPanel({
    required this.reading,
    required this.sensitivity,
    required this.isCalibrated,
    required this.onCalibrate,
    required this.onSensitivityChanged,
    super.key,
  });

  final ValueListenable<TiltReading> reading;
  final double sensitivity;
  final bool isCalibrated;
  final VoidCallback? onCalibrate;
  final ValueChanged<double> onSensitivityChanged;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.sensors),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ValueListenableBuilder<TiltReading>(
                      valueListenable: reading,
                      builder: (context, value, child) => Text(
                        'X ${value.tilt.dx.toStringAsFixed(2)}   '
                        'Y ${value.tilt.dy.toStringAsFixed(2)}   '
                        'Z ${value.z.toStringAsFixed(2)} m/s²',
                      ),
                    ),
                  ),
                  Icon(
                    isCalibrated ? Icons.check_circle : Icons.circle_outlined,
                    color: isCalibrated
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.outline,
                    size: 20,
                  ),
                ],
              ),
              Row(
                children: [
                  const Text('Sensibilidad'),
                  Expanded(
                    child: Slider(
                      min: 0.5,
                      max: 2,
                      divisions: 15,
                      label: sensitivity.toStringAsFixed(1),
                      value: sensitivity,
                      onChanged: onSensitivityChanged,
                    ),
                  ),
                  Text(sensitivity.toStringAsFixed(1)),
                  IconButton(
                    tooltip: 'Calibrar punto neutro',
                    onPressed: onCalibrate,
                    icon: const Icon(Icons.center_focus_strong),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  isCalibrated
                      ? 'Punto neutro calibrado'
                      : 'Sin calibrar · mantén el teléfono en posición neutra',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      );
}
