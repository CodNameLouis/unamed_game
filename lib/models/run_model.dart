class RunModel {
  final String? id;
  final String userId;
  final int score;
  final int enemiesKilled;
  final int durationSeconds;
  final DateTime? createdAt;

  RunModel({
    this.id,
    required this.userId,
    required this.score,
    this.enemiesKilled = 0,
    this.durationSeconds = 0,
    this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'score': score,
      'enemies_killed': enemiesKilled,
      'duration_seconds': durationSeconds,
    };
  }

  factory RunModel.fromJson(Map<String, dynamic> json) {
    return RunModel(
      id: json['id'],
      userId: json['user_id'],
      score: json['score'],
      enemiesKilled: json['enemies_killed'] ?? 0,
      durationSeconds: json['duration_seconds'] ?? 0,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
    );
  }
}