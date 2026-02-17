import 'package:endless_runner/models/leaderboarder_entry.dart';
import 'package:flutter/material.dart';

import '../../services/supabase_service.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final _supabaseService = SupabaseService();
  
  List<LeaderboardEntry> _entries = [];
  int _myBestScore = 0;
  int? _myRank;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      // Carrega tudo em paralelo para ser mais rápido
      final results = await Future.wait([
        _supabaseService.getLeaderboard(),
        _supabaseService.getBestScore(),
        _supabaseService.getPlayerRank(),
      ]);

      if (mounted) {
        setState(() {
          _entries = results[0] as List<LeaderboardEntry>;
          _myBestScore = results[1] as int;
          _myRank = results[2] as int?;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Erro ao carregar leaderboard: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🏆 RANKING GLOBAL'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      backgroundColor: const Color(0xFF1a1a2e), // Fundo escuro
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.deepPurple))
          : Column(
              children: [
                // Cartão do Jogador Atual
                _buildMyStats(),
                
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'TOP 100 JOGADORES',
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),

                // Lista de Ranking
                Expanded(
                  child: _entries.isEmpty
                      ? const Center(
                          child: Text(
                            'Nenhum recorde ainda.\nSeja o primeiro!',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white54),
                          ),
                        )
                      : ListView.builder(
                          itemCount: _entries.length,
                          padding: const EdgeInsets.only(bottom: 20),
                          itemBuilder: (context, index) {
                            final entry = _entries[index];
                            return _buildRankItem(index + 1, entry);
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildMyStats() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4527a0), Color(0xFF7b1fa2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('MEU BEST', '$_myBestScore'),
          Container(width: 1, height: 40, color: Colors.white24),
          _buildStatItem('MINHA POSIÇÃO', _myRank != null ? '#$_myRank' : '-'),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildRankItem(int rank, LeaderboardEntry entry) {
    Color rankColor = Colors.white;
    double fontSize = 16;
    IconData? trophyIcon;

    if (rank == 1) {
      rankColor = const Color(0xFFFFD700); // Dourado
      fontSize = 20;
      trophyIcon = Icons.emoji_events;
    } else if (rank == 2) {
      rankColor = const Color(0xFFC0C0C0); // Prata
      fontSize = 18;
    } else if (rank == 3) {
      rankColor = const Color(0xFFCD7F32); // Bronze
      fontSize = 18;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Posição
          SizedBox(
            width: 40,
            child: trophyIcon != null
                ? Icon(trophyIcon, color: rankColor)
                : Text(
                    '#$rank',
                    style: TextStyle(
                      color: rankColor,
                      fontWeight: FontWeight.bold,
                      fontSize: fontSize,
                    ),
                  ),
          ),
          
          const SizedBox(width: 10),
          
          // Nome
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.nickname,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '💀 ${entry.enemiesKilled} Inimigos',
                  style: const TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ],
            ),
          ),
          
          // Score
          Text(
            '${entry.score}',
            style: const TextStyle(
              color: Colors.greenAccent,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}