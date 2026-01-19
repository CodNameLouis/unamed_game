import 'dart:math';

import 'package:flame/components.dart';

import '../../models/obstacle_type.dart';
import '../components/obstacle.dart';
import '../endless_runner_game.dart';

class SpawnManager extends Component with HasGameRef<EndlessRunnerGame> {
  
  final Random _random = Random();
  
  double spawnTimer = 0;
  double spawnInterval = 2.0; // Segundos entre spawns
  double minSpawnInterval = 0.8; // Mínimo intervalo
  
  @override
  void update(double dt) {
    super.update(dt);
    
    if (gameRef.isGameOver) return;
    
    spawnTimer += dt;
    
    if (spawnTimer >= spawnInterval) {
      spawnTimer = 0;
      _spawnObstacle();
      _adjustDifficulty();
    }
  }

  void _spawnObstacle() {
    // Escolhe tipo aleatório
    const types = ObstacleType.values;
    final randomType = types[_random.nextInt(types.length)];
    
    final obstacle = Obstacle(type: randomType);
    gameRef.add(obstacle);
  }

  void _adjustDifficulty() {
    // Diminui o intervalo de spawn gradualmente
    if (spawnInterval > minSpawnInterval) {
      spawnInterval -= 0.05;
    }
    
    // Aumenta a velocidade do jogo gradualmente
    if (gameRef.gameSpeed < 500) {
      gameRef.gameSpeed += 5;
    }
  }
}