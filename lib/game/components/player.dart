import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../models/player_state.dart';
import '../endless_runner_game.dart';

class Player extends PositionComponent with HasGameRef<EndlessRunnerGame>, CollisionCallbacks {
  
  // Estado
  PlayerState state = PlayerState.running;
  
  // Física
  double velocityY = 0;
  final double gravity = 1000;
  final double jumpForce = -460;
  
  // Define onde é o CHÃO REAL (coordenada Y da linha verde)
  double floorY = 0;

  // Tamanhos
  final Vector2 runningSize = Vector2(50, 80);
  final Vector2 duckingSize = Vector2(50, 40);
  
  // Timers
  double attackTimer = 0;
  double hitTimer = 0;
  bool isInvincible = false;

  Player() : super(size: Vector2(50, 80));

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // O chão começa 100 pixels antes do fim da tela
    floorY = gameRef.size.y - 100;
    
    // Posiciona o player com os pés no chão
    position = Vector2(100, floorY - size.y);
    
    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    if (state == PlayerState.dead) return;
    
    // --- 1. TIMERS ---
    if (isInvincible) {
      hitTimer -= dt;
      if (hitTimer <= 0) isInvincible = false;
    }
    
    if (state == PlayerState.attacking) {
      attackTimer -= dt;
      if (attackTimer <= 0) {
        state = PlayerState.running;
      }
    }

    // --- 2. FÍSICA ---
    // Aplica gravidade sempre
    velocityY += gravity * dt;
    position.y += velocityY * dt;

    // --- 3. COLISÃO COM O CHÃO (Baseado nos PÉS) ---
    // Calcula onde estão os pés do player agora
    double feetY = position.y + size.y;

    // Se os pés passaram do chão...
    if (feetY >= floorY) {
      // Ajusta a posição para ficar exatamente em cima do chão
      position.y = floorY - size.y;
      velocityY = 0;
      
      // Lógica de aterrissagem
      if (state == PlayerState.jumping || state == PlayerState.falling) {
        state = PlayerState.running;
      }
      
      // Recupera do hit
      if (state == PlayerState.hit) {
         Future.delayed(const Duration(milliseconds: 200), () {
           if (state == PlayerState.hit) state = PlayerState.running;
         });
      }
    } else {
      // ESTÁ NO AR
      // Se estava pulando e começou a cair, muda para falling
      if (state == PlayerState.jumping && velocityY > 0) {
        state = PlayerState.falling;
      }
    }
  }

  // Helper para saber se está no chão
  bool get isOnGround => (position.y + size.y) >= floorY - 1; // margem de erro pequena

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    Color color;
    switch (state) {
      case PlayerState.running: color = Colors.blue; break;
      case PlayerState.jumping: color = Colors.cyan; break;
      case PlayerState.falling: color = Colors.cyan.shade700; break;
      case PlayerState.ducking: color = Colors.indigo; break;
      case PlayerState.attacking: color = Colors.orange; break;
      case PlayerState.hit: color = Colors.red; break;
      case PlayerState.dead: color = Colors.grey; break;
    }
    
    if (isInvincible && (hitTimer * 10).toInt().isEven) {
      color = color.withOpacity(0.5);
    }
    
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), Paint()..color = color);
    
    if (state == PlayerState.attacking) {
      canvas.drawRect(
        Rect.fromLTWH(size.x, size.y * 0.3, 40, 20), 
        Paint()..color = Colors.yellow
      );
    }
  }

  // --- CONTROLES ---

  void jump() {
    if (isOnGround && state != PlayerState.ducking) {
      state = PlayerState.jumping;
      velocityY = jumpForce;
      // Pequeno empurrão pra cima para sair do chão
      position.y -= 2; 
    }
  }

  void duck() {
    if (isOnGround && state == PlayerState.running) {
      state = PlayerState.ducking;
      size = duckingSize;
      // Ao mudar o tamanho, ajusta o Y para os pés continuarem no chão
      position.y = floorY - duckingSize.y;
    }
  }

  void standUp() {
    if (state == PlayerState.ducking) {
      state = PlayerState.running;
      size = runningSize;
      // Ao levantar, ajusta o Y para crescer "para cima"
      position.y = floorY - runningSize.y;
    }
  }

  void attack() {
    if (isOnGround && state == PlayerState.running) {
      state = PlayerState.attacking;
      attackTimer = 0.3;
    }
  }

  void takeDamage() {
    if (isInvincible || state == PlayerState.dead) return;
    
    gameRef.lives--;
    if (gameRef.lives <= 0) {
      state = PlayerState.dead;
      gameRef.gameOver();
    } else {
      isInvincible = true;
      hitTimer = 1.0;
      state = PlayerState.hit;
    }
  }
  
  bool get isAttacking => state == PlayerState.attacking;
}