class LeaderboardEntry {
  final String nickname;
  final int score;
  final int enemiesKilled;
  final DateTime createdAt;

  LeaderboardEntry({
    required this.nickname,
    required this.score,
    required this.enemiesKilled,
    required this.createdAt,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      nickname: json['nickname'] ?? 'Jogador',
      score: json['score'] ?? 0,
      enemiesKilled: json['enemies_killed'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}