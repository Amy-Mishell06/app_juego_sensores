import 'package:flutter/widgets.dart';

class TiltReading {
  const TiltReading({required this.tilt, required this.z});

  final Offset tilt;
  final double z;
}
