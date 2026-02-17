import 'dart:math'; // IMPORTANTE: Adicionei para o Random

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import '../../models/player_state.dart';
import '../endless_runner_game.dart';

class Player extends SpriteAnimationGroupComponent<PlayerState>
    with HasGameReference<EndlessRunnerGame>, CollisionCallbacks {
  // Física
  double velocityY = 0;
  final double gravity = 1000;
  final double jumpForce = -460;
  double floorY = 0;

  // Variáveis para o Ataque Aleatório
  final Random _random = Random();
  final List<SpriteAnimation> _attackAnimations = [];

  // Timers
  double attackTimer = 0;
  double hitTimer = 0;
  bool isInvincible = false;
  // Tamanho normal (em pé)
  final Vector2 spriteSize = Vector2(64, 64);

  // Tamanho agachado (mais baixo)
  final Vector2 duckingSize = Vector2(
    64,
    32,
  ); // Ajustei para 32 para ficar bem baixo

  Player() : super(size: Vector2(64, 64));

  @override
  Future<void> onLoad() async {
    // --- 1. CARREGAR CORRIDA E PULO ---
    // (Ajuste o amount/stepTime conforme seus arquivos reais)

    final runSprite = await game.loadSprite('Run.png');

    final runData = SpriteAnimationData.sequenced(
      amount: 8, // Quantos frames tem seu run.png?
      stepTime: 0.1,
      textureSize: Vector2(
        runSprite.originalSize.x / 8,
        runSprite.originalSize.y,
      ),
    );
    final runAnimation = SpriteAnimation.fromFrameData(
      runSprite.image,
      runData,
    );

    // --- CARREGAR AGACHAR (DUCK) ---
    const int duckAmount = 3; // <--- SE TIVER MAIS FRAMES, ALTERE AQUI

    final duckSprite = await game.loadSprite('duck.png');
    final duckData = SpriteAnimationData.sequenced(
      amount: duckAmount,
      stepTime: 0.1,
      textureSize: Vector2(
        duckSprite.originalSize.x / duckAmount,
        duckSprite.originalSize.y,
      ),
    );
    final duckAnimation = SpriteAnimation.fromFrameData(
      duckSprite.image,
      duckData,
    );

    final jumpSprite = await game.loadSprite('Jump.png');
    final jumpData = SpriteAnimationData.sequenced(
      amount: 12, // Quantos frames tem seu jump.png?
      stepTime: 0.1,
      textureSize: Vector2(
        jumpSprite.originalSize.x / 12,
        jumpSprite.originalSize.y,
      ),
    );
    final jumpAnimation = SpriteAnimation.fromFrameData(
      jumpSprite.image,
      jumpData,
    );

    // --- 2. CARREGAR OS 3 ATAQUES COM FRAMES DIFERENTES ---

    // Lista de configuração: Nome do Arquivo + Quantidade de Frames
    final attackConfigs = [
      {'file': 'Attack_1.png', 'amount': 6},
      {'file': 'Attack_2.png', 'amount': 4},
      {'file': 'Attack_3.png', 'amount': 3},
    ];

    // Limpa a lista para garantir (opcional)
    _attackAnimations.clear();

    for (var config in attackConfigs) {
      final fileName = config['file'] as String;
      final amount =
          config['amount'] as int; // Pega o número específico deste arquivo

      final sprite = await game.loadSprite(fileName);

      final data = SpriteAnimationData.sequenced(
        amount: amount, // <--- Usa o número correto aqui!
        stepTime: 0.08,
        // E divide pelo número correto aqui também!
        textureSize: Vector2(
          sprite.originalSize.x / amount,
          sprite.originalSize.y,
        ),
        loop: false,
      );

      _attackAnimations.add(SpriteAnimation.fromFrameData(sprite.image, data));
    }

    // --- 3. MAPEAMENTO INICIAL ---
    animations = {
      PlayerState.running: runAnimation,
      PlayerState.jumping: jumpAnimation,
      PlayerState.falling: jumpAnimation,
      PlayerState.ducking: duckAnimation,
      // Começa com o ataque 1 como padrão, mas vamos mudar isso dinamicamente
      PlayerState.attacking: _attackAnimations[0],
      PlayerState.hit: jumpAnimation, // Ideal: hurt.png
      PlayerState.dead: jumpAnimation, // Ideal: dead.png
    };

    current = PlayerState.running;

    // Configuração de Posição
    floorY = game.size.y - 100;
    position = Vector2(100, floorY - size.y);

    // Hitbox (Ajuste conforme o desenho do samurai)
    add(RectangleHitbox(position: Vector2(20, 10), size: Vector2(24, 54)));

    await super.onLoad();
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (current == PlayerState.dead) return;

    // Timers
    if (isInvincible) {
      hitTimer -= dt;
      if (hitTimer <= 0) {
        isInvincible = false;
        opacity = 1.0;
      } else {
        opacity = (hitTimer * 10).toInt().isEven ? 0.5 : 1.0;
      }
    }

    if (current == PlayerState.attacking) {
      // Verifica se o TICKER da animação terminou
      if (animationTicker?.done() == true) {
        current = PlayerState.running;
      }
    }

    // Física
    velocityY += gravity * dt;
    position.y += velocityY * dt;

    // Colisão Chão
    double feetY = position.y + size.y;

    if (feetY >= floorY) {
      position.y = floorY - size.y;
      velocityY = 0;

      if (current == PlayerState.jumping || current == PlayerState.falling) {
        current = PlayerState.running;
      }

      if (current == PlayerState.hit) {
        Future.delayed(const Duration(milliseconds: 200), () {
          if (current == PlayerState.hit) current = PlayerState.running;
        });
      }
    } else {
      if (current == PlayerState.jumping && velocityY > 0) {
        current = PlayerState.falling;
      }
    }
  }

  // --- MUDANÇA PRINCIPAL AQUI ---
  void attack() {
    if (isOnGround && current == PlayerState.running) {
      // 1. Sorteia o ataque
      final index = _random.nextInt(3);
      final randomAttackAnim = _attackAnimations[index];

      // 2. CORREÇÃO DO ERRO:
      // O mapa 'animations' é protegido (somente leitura).
      // Precisamos criar uma CÓPIA dele que seja editável.
      final newAnimationsMap = Map<PlayerState, SpriteAnimation>.of(
        animations!,
      );

      // 3. Atualiza o ataque nessa cópia
      newAnimationsMap[PlayerState.attacking] = randomAttackAnim;

      // 4. Devolve o mapa atualizado para o componente
      animations = newAnimationsMap;

      // 5. Muda o estado e reseta o ticker
      current = PlayerState.attacking;
      animationTicker?.reset();
    }
  }

  // ... Resto dos métodos (jump, duck, etc) iguais ...

  void jump() {
    if (isOnGround && current != PlayerState.ducking) {
      current = PlayerState.jumping;
      velocityY = jumpForce;
      position.y -= 2;
    }
  }

  void duck() {
    // Só agacha se estiver no chão e correndo (ou parado)
    if (isOnGround && current == PlayerState.running) {
      // 1. Muda estado visual
      current = PlayerState.ducking;

      // 2. Diminui o tamanho físico (Hitbox diminui junto)
      size = duckingSize; // Definido lá em cima como Vector2(64, 40)

      // 3. Ajusta a posição Y
      // Como o personagem ficou menor, precisamos "empurrá-lo" para baixo
      // para que os pés continuem tocando o chão.
      position.y = floorY - duckingSize.y;
    }
  }

  void standUp() {
    // Só levanta se estiver agachado
    if (current == PlayerState.ducking) {
      // 1. Muda estado visual
      current = PlayerState.running;

      // 2. Restaura o tamanho original
      size = spriteSize; // Definido lá em cima como Vector2(64, 64)

      // 3. Ajusta a posição Y
      // O personagem cresceu, então a posição Y (topo) sobe
      position.y = floorY - spriteSize.y;
    }
  }

  void takeDamage() {
    if (isInvincible || current == PlayerState.dead) return;

    game.lives--;
    if (game.lives <= 0) {
      current = PlayerState.dead;
      game.gameOver();
    } else {
      isInvincible = true;
      hitTimer = 1.0;
      current = PlayerState.hit;
    }
  }

  bool get isOnGround => (position.y + size.y) >= floorY - 1;
  bool get isAttacking => current == PlayerState.attacking;
}
