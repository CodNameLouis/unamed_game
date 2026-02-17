import 'package:endless_runner/models/leaderboarder_entry.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_config.dart';
import '../models/run_model.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  SupabaseClient get client => Supabase.instance.client;

  String? _userId;
  String? get userId => _userId;

  // Inicializa o Supabase e faz login anônimo
  Future<void> initialize() async {
    await Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      anonKey: SupabaseConfig.supabaseAnonKey,
    );

    await _ensureUser();
  }

  // Garante que existe um usuário (anônimo ou recuperado)
  Future<void> _ensureUser() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUserId = prefs.getString('user_id');

    // Se já tem user_id salvo, usa ele
    if (savedUserId != null && savedUserId.isNotEmpty) {
      _userId = savedUserId;
      debugPrint('✅ Usuário recuperado: $_userId');
      return;
    }

    // Senão, tenta pegar da sessão atual
    final session = client.auth.currentSession;
    if (session != null) {
      _userId = session.user.id;
      await prefs.setString('user_id', _userId!);
      debugPrint('✅ Sessão ativa: $_userId');
      return;
    }

    // Se não tem nada, faz login anônimo
    try {
      final response = await client.auth.signInAnonymously();
      _userId = response.user?.id;

      if (_userId != null) {
        await prefs.setString('user_id', _userId!);
        await _createProfile();
        debugPrint('✅ Novo usuário anônimo: $_userId');
      }
    } catch (e) {
      debugPrint('❌ Erro ao criar usuário: $e');
    }
  }

  // Cria perfil no banco
  Future<void> _createProfile() async {
    if (_userId == null) return;

    try {
      await client.from('profiles').insert({
        'id': _userId,
        'nickname': 'Jogador ${_userId!.substring(0, 8)}',
      });
    } catch (e) {
      debugPrint('⚠️ Erro ao criar perfil (pode já existir): $e');
    }
  }

  // Salva uma partida (run)
  Future<bool> saveRun(RunModel run) async {
    if (_userId == null) {
      debugPrint('❌ Sem usuário para salvar run');
      return false;
    }

    try {
      await client.from('runs').insert(run.toJson());
      debugPrint('✅ Run salva! Score: ${run.score}');
      return true;
    } catch (e) {
      debugPrint('❌ Erro ao salvar run: $e');
      return false;
    }
  }

  // Busca o melhor score do jogador
  Future<int> getBestScore() async {
    if (_userId == null) return 0;

    try {
      final response = await client
          .from('runs')
          .select('score')
          .eq('user_id', _userId!)
          .order('score', ascending: false)
          .limit(1)
          .maybeSingle();

      return response?['score'] ?? 0;
    } catch (e) {
      debugPrint('❌ Erro ao buscar melhor score: $e');
      return 0;
    }
  }

  // Busca o leaderboard (top 100)
  Future<List<LeaderboardEntry>> getLeaderboard() async {
    try {
      final response = await client.from('leaderboard').select().limit(100);

      return (response as List)
          .map((json) => LeaderboardEntry.fromJson(json))
          .toList();
    } catch (e) {
      debugPrint('❌ Erro ao buscar leaderboard: $e');
      return [];
    }
  }

  // Busca posição do jogador no ranking
  Future<int?> getPlayerRank() async {
    if (_userId == null) return null;

    try {
      final bestScore = await getBestScore();
      if (bestScore == 0) return null;

      final response = await client
          .from('runs')
          .select('score')
          .gte('score', bestScore)
          .order('score', ascending: false);

      return (response as List).length;
    } catch (e) {
      debugPrint('❌ Erro ao buscar rank: $e');
      return null;
    }
  }

  // ... resto da classe ...

  // Atualiza o nickname do usuário
  Future<bool> updateNickname(String newNickname) async {
    if (_userId == null) return false;

    try {
      await client
          .from('profiles')
          .update({'nickname': newNickname})
          .eq('id', _userId!);

      return true;
    } catch (e) {
      debugPrint('❌ Erro ao atualizar nickname: $e');
      return false;
    }
  }

  // Busca o nickname atual
  Future<String> getCurrentNickname() async {
    if (_userId == null) return 'Jogador';

    try {
      final response = await client
          .from('profiles')
          .select('nickname')
          .eq('id', _userId!)
          .maybeSingle();

      return response?['nickname'] ?? 'Jogador';
    } catch (e) {
      return 'Jogador';
    }
  }
}
