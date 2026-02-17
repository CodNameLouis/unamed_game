// ignore_for_file: unused_local_variable

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../models/obstacle_type.dart';
import '../../models/player_state.dart';
import '../endless_runner_game.dart';
import 'player.dart';

class Obstacle extends PositionComponent
    with HasGameReference<EndlessRunnerGame>, CollisionCallbacks {
  final ObstacleType type;
  bool isDestroyed = false;

  Obstacle({required this.type}) : super();

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    final groundY = game.size.y - 100;

    // Define tamanho e posição baseado no tipo
    switch (type) {
      case ObstacleType.low:
        // Obstáculo baixo (tronco) - precisa pular
        size = Vector2(40, 40);
        position = Vector2(game.size.x + 50, groundY - size.y);
        break;

      case ObstacleType.high:
        // Obstáculo alto (galho) - precisa agachar
        size = Vector2(60, 30);
        position = Vector2(game.size.x + 50, groundY - 70);
        break;

      case ObstacleType.enemy:
        // Inimigo - precisa atacar
        size = Vector2(45, 50);
        position = Vector2(game.size.x + 50, groundY - size.y);
        break;
    }

    // Adiciona hitbox para colisão
    add(RectangleHitbox());
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    Color color;
    String label;

    switch (type) {
      case ObstacleType.low:
        color = const Color(0xFF8B4513); // Marrom (tronco)
        label = '🪵';
        break;
      case ObstacleType.high:
        color = const Color(0xFF228B22); // Verde (galho)
        label = '🌿';
        break;
      case ObstacleType.enemy:
        color = const Color(0xFF800080); // Roxo (inimigo)
        label = '👾';
        break;
    }

    // Desenha o obstáculo
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint()..color = color,
    );

    // Borda
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (isDestroyed) return;

    // Move para a esquerda
    position.x -= game.gameSpeed * dt;

    // Remove se saiu da tela
    if (position.x < -size.x) {
      removeFromParent();
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);

    if (other is Player && !isDestroyed) {
      _handlePlayerCollision(other);
    }
  }

  void _handlePlayerCollision(Player player) {
    switch (type) {
      case ObstacleType.low:
        // Obstáculo baixo: seguro se estiver pulando ou caindo
        // ERRO ANTIGO: player.state
        // CORREÇÃO:    player.current
        if (player.current != PlayerState.jumping &&
            player.current != PlayerState.falling) {
          player.takeDamage();
        }
        break;

      case ObstacleType.high:
        // Obstáculo alto: seguro se estiver agachado
        if (player.current != PlayerState.ducking) {
          player.takeDamage();
        }
        break;

      case ObstacleType.enemy:
        // Inimigo: precisa atacar
        // Obs: player.isAttacking continua funcionando pois é um getter que criamos
        if (player.isAttacking) {
          _destroy();
          game.score += 50;
        } else {
          player.takeDamage();
        }
        break;
    }
  }

  void _destroy() {
    isDestroyed = true;

    // Incrementa contador de inimigos mortos
    if (type == ObstacleType.enemy) {
      game.enemiesKilled++;
    }

    removeFromParent();
  }
}
