import 'package:flutter/widgets.dart';

class TrailParticle {
  TrailParticle({required this.position, required this.drift});

  static const double lifetime = 0.36;
  static const double maximumRadius = 4.5;

  Offset position;
  final Offset drift;
  double age = 0;

  double get remainingLife => (1 - age / lifetime).clamp(0.0, 1.0).toDouble();
  double get radius => maximumRadius * remainingLife;
  double get opacity => 0.48 * remainingLife;

  void update(double dt) {
    age += dt;
    position += drift * dt;
  }
}
