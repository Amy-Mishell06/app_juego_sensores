import 'package:material_ui/material_ui.dart';

class DirectionalControls extends StatelessWidget {
  const DirectionalControls({required this.onTilt, super.key});

  final ValueChanged<Offset> onTilt;

  Widget _direction(IconData icon, Offset value) => Listener(
        onPointerDown: (_) => onTilt(value),
        onPointerUp: (_) => onTilt(Offset.zero),
        onPointerCancel: (_) => onTilt(Offset.zero),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 32),
        ),
      );

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _direction(Icons.arrow_back, const Offset(-6, 0)),
          _direction(Icons.arrow_upward, const Offset(0, -6)),
          _direction(Icons.arrow_downward, const Offset(0, 6)),
          _direction(Icons.arrow_forward, const Offset(6, 0)),
        ],
      );
}
