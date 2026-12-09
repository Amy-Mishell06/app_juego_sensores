import 'package:material_ui/material_ui.dart';

import '../game/gravity_game.dart';

class GameHud extends StatelessWidget {
  const GameHud({required this.game, required this.bestScore, super.key});

  final GravityGame game;
  final int bestScore;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text('Puntos: ${game.score}',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                Text('Nivel: ${game.level.number}',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                Text('Vidas: ${game.lives}',
                    style: const TextStyle(fontSize: 20)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Progreso del nivel'),
                    Text('${game.targetsUntilNextLevel} objetivos'),
                  ],
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: game.level.progress(game.score, game.settings),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Récord: $bestScore'),
                Row(
                  children: [
                    const Icon(Icons.shield, size: 18),
                    const SizedBox(width: 4),
                    Text('Escudos: ${game.shieldCharges}'),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
}
