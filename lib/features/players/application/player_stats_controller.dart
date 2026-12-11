import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../import_list/application/roster_controller.dart';
import '../domain/player_stats.dart';

/// Gols, cartões, pagamento e presença de cada jogador, pela posição na
/// lista (o mesmo id usado no sorteio).
class PlayerStatsController extends Notifier<Map<int, PlayerStats>> {
  // Lista nova (outros nomes) começa uma pelada do zero.
  @override
  Map<int, PlayerStats> build() {
    ref.watch(
      rosterProvider.select((players) => players.map((p) => p.name).join('\n')),
    );
    return const {};
  }

  PlayerStats of(int id) => state[id] ?? PlayerStats.empty;

  void _set(int id, PlayerStats stats) {
    state = {...state, id: stats};
  }

  void addGoal(int id, [int delta = 1]) => _set(id, of(id).addGoals(delta));

  void addCard(int id, CardType type, [int delta = 1]) =>
      _set(id, of(id).addCards(type, delta));

  void setPayment(int id, Payment payment) =>
      _set(id, of(id).copyWith(payment: payment));

  void setPresence(int id, Presence presence) =>
      _set(id, of(id).copyWith(mark: presence));

  /// Faltou ↔ sem marcação. Usado no toque longo e no modo Marcar faltas.
  void toggleAbsent(int id) => setPresence(
    id,
    of(id).mark == Presence.absent ? Presence.unmarked : Presence.absent,
  );

  /// Volta o jogador para como estava (Desfazer).
  void restore(int id, PlayerStats stats) => _set(id, stats);
}

final playerStatsProvider =
    NotifierProvider<PlayerStatsController, Map<int, PlayerStats>>(
      PlayerStatsController.new,
    );

/// Ids de quem está marcado como Faltou.
final absentIdsProvider = Provider<Set<int>>((ref) {
  final stats = ref.watch(playerStatsProvider);
  return {
    for (final entry in stats.entries)
      if (entry.value.isAbsent) entry.key,
  };
});
