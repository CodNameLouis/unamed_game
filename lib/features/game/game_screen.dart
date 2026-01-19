import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../../game/endless_runner_game.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late EndlessRunnerGame _game;

  @override
  void initState() {
    super.initState();
    _game = EndlessRunnerGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Jogo
          GameWidget(
            game: _game,
            overlayBuilderMap: {
              'GameOver': (context, game) => _GameOverOverlay(
                game: game as EndlessRunnerGame,
                onRestart: () {
                  setState(() {
                    _game = EndlessRunnerGame();
                  });
                },
                onExit: () {
                  Navigator.pop(context);
                },
              ),
            },
          ),
          
          // HUD
          _HudOverlay(game: _game),
          
          // Indicadores de controle
          const _ControlHints(),
        ],
      ),
    );
  }
}

class _HudOverlay extends StatelessWidget {
  final EndlessRunnerGame game;

  const _HudOverlay({required this.game});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 16,
      left: 16,
      right: 16,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Vidas
          ValueListenableBuilder<int>(
            valueListenable: _LivesNotifier(game),
            builder: (context, lives, _) {
              return Row(
                children: List.generate(3, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Icon(
                      index < game.lives ? Icons.favorite : Icons.favorite_border,
                      color: Colors.red,
                      size: 28,
                    ),
                  );
                }),
              );
            },
          ),
          
          // Score
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(8),
            ),
            child: StreamBuilder(
              stream: Stream.periodic(const Duration(milliseconds: 100)),
              builder: (context, _) {
                return Text(
                  'Score: ${game.score}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LivesNotifier extends ValueNotifier<int> {
  final EndlessRunnerGame game;
  
  _LivesNotifier(this.game) : super(game.lives);
}

class _ControlHints extends StatelessWidget {
  const _ControlHints();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 16,
      left: 16,
      right: 16,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Lado esquerdo
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _hintText('⬆️ Toque cima = Pular'),
              _hintText('⬇️ Toque baixo = Agachar'),
            ],
          ),
          // Lado direito
          _hintText('⚔️ Toque = Atacar'),
        ],
      ),
    );
  }

  Widget _hintText(String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black38,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white70, fontSize: 12),
      ),
    );
  }
}

class _GameOverOverlay extends StatelessWidget {
  final EndlessRunnerGame game;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  const _GameOverOverlay({
    required this.game,
    required this.onRestart,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              '💀 GAME OVER 💀',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Score: ${game.score}',
              style: const TextStyle(
                fontSize: 32,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: onRestart,
              icon: const Icon(Icons.replay),
              label: const Text('JOGAR NOVAMENTE'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: onExit,
              icon: const Icon(Icons.home),
              label: const Text('MENU'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}