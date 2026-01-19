import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../endless_runner_game.dart';

class Ground extends PositionComponent with HasGameRef<EndlessRunnerGame> {
  
  Ground() : super();

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Posiciona na parte inferior da tela
    size = Vector2(gameRef.size.x, 100);
    position = Vector2(0, gameRef.size.y - 100);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    // Chão verde
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint()..color = const Color(0xFF228B22),
    );
    
    // Linha do topo do chão (grama)
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, 10),
      Paint()..color = const Color(0xFF32CD32),
    );
  }
}