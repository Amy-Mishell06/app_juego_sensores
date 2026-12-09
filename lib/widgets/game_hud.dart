import 'package:material_ui/material_ui.dart';

import '../game/gravity_game.dart';

class GameHud extends StatelessWidget {
  const GameHud({
    required this.game,
    required this.bestScore,
    required this.sensorStatus,
    super.key,
  });

  final GravityGame game;
  final int bestScore;
  final String sensorStatus;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 18,
              runSpacing: 4,
              children: [
                _stat(
                  Icons.stars_rounded,
                  'Puntos',
                  game.score,
                  Colors.deepOrange,
                ),
                _stat(
                  Icons.trending_up,
                  'Nivel',
                  game.level.number,
                  Colors.indigo,
                ),
                _stat(
                  Icons.favorite,
                  'Vidas',
                  game.lives,
                  Colors.redAccent,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  runAlignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 2,
                  children: [
                    const Text('Progreso del nivel'),
                    Text('${game.targetsUntilNextLevel} objetivos'),
                  ],
                ),
                const SizedBox(height: 6),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(
                    end: game.level.progress(game.score, game.settings),
                  ),
                  duration: const Duration(milliseconds: 240),
                  builder: (context, progress, child) =>
                      LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              runAlignment: WrapAlignment.center,
              spacing: 14,
              runSpacing: 2,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.emoji_events, size: 18),
                    const SizedBox(width: 4),
                    Text('Récord: $bestScore'),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.shield, size: 18),
                    const SizedBox(width: 4),
                    Text('Escudos: ${game.shieldCharges}'),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      sensorStatus == 'Acelerómetro'
                          ? Icons.sensors
                          : Icons.gamepad,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(sensorStatus),
                  ],
                ),
              ],
            ),
          ),
        ],
      );

  Widget _stat(IconData icon, String label, int value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 5),
          Text('$label '),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, animation) =>
                FadeTransition(opacity: animation, child: child),
            child: Text(
              '$value',
              key: ValueKey<int>(value),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
