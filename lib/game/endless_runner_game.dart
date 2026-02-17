import 'package:endless_runner/models/run_model.dart';
import 'package:endless_runner/services/supabase_service.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import 'components/ground.dart';
import 'components/player.dart';
import 'managers/spawn_manager.dart';

class EndlessRunnerGame extends FlameGame
    with HasCollisionDetection, TapCallbacks {
  // Componentes
  late Player player;
  late SpawnManager spawnManager;

  // Pontuação
  int score = 0;
  int lives = 3;
  int enemiesKilled = 0;
  DateTime? gameStartTime;

  // Velocidade do jogo
  double gameSpeed = 200;

  // Estado do jogo
  bool isGameOver = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    gameStartTime = DateTime.now();

    // Fundo (céu)
    add(
      RectangleComponent(
        position: Vector2.zero(),
        size: size,
        paint: Paint()..color = const Color(0xFF87CEEB),
      ),
    );

    // Chão
    add(Ground());

    // Player
    player = Player();
    add(player);

    // Spawn Manager
    spawnManager = SpawnManager();
    add(spawnManager);

    debugPrint('🎮 Jogo carregado! Tela: ${size.x} x ${size.y}');
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (isGameOver) return;

    // Incrementa score com o tempo
    score += (dt * 10).toInt();
  }

  // --- CONTROLES POR TOQUE ---

  @override
  void onTapDown(TapDownEvent event) {
    if (isGameOver) return;

    final touchX = event.canvasPosition.x;
    final touchY = event.canvasPosition.y;

    // Divide a tela em regiões
    final screenWidth = size.x;
    final screenHeight = size.y;

    // Lado esquerdo: pular / agachar
    if (touchX < screenWidth / 2) {
      // Metade superior: pular
      if (touchY < screenHeight / 2) {
        player.jump();
      }
      // Metade inferior: agachar
      else {
        player.duck();
      }
    }
    // Lado direito: atacar
    else {
      player.attack();
    }
  }

  @override
  void onTapUp(TapUpEvent event) {
    // Soltar o agachar quando tirar o dedo
    player.standUp();
  }

  void gameOver() async {
    isGameOver = true;

    // Calcula duração da partida
    final duration = gameStartTime != null
        ? DateTime.now().difference(gameStartTime!).inSeconds
        : 0;

    // Salva no Supabase
    final service = SupabaseService();
    if (service.userId != null) {
      final run = RunModel(
        userId: service.userId!,
        score: score,
        enemiesKilled: enemiesKilled,
        durationSeconds: duration,
      );

      await service.saveRun(run);
    }

    overlays.add('GameOver');
  }
}
