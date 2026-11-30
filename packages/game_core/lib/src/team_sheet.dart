import 'package:match_engine/match_engine.dart';
import 'domain.dart';
import 'formation.dart';
import 'ratings.dart';

TeamSheet teamSheetFor(Club club) {
  final lineup = club.lineup;
  if (lineup == null) throw StateError('Missing lineup for ${club.id.value}');
  final available = {
    for (var i = 0; i < club.squad.length; i++)
      club.squad[i].id: (club.squad[i], i + 1),
  };
  EnginePlayer select(PlayerId id) {
    final entry = available[id];
    if (entry == null) throw StateError('Unknown squad player ${id.value}');
    final (player, number) = entry;
    if (player.injuryDays > 0 || player.suspensionMatches > 0) {
      throw StateError('Unavailable player ${id.value}');
    }
    final slot = lineup.starters.indexOf(id);
    return EnginePlayer(
      id.value,
      number,
      player.position.name,
      attributes: player.attributes.toJson().cast<String, int>(),
      positionFit: slot < 0
          ? 1
          : positionFit(
              player,
              formationSlots(club.tactic?.formation ?? Formation.f442)[slot],
            ),
      fitness: player.fitness,
      morale: player.morale,
    );
  }

  final tactic = club.tactic;
  return TeamSheet(
    lineup.starters.map(select).toList(),
    lineup.bench.map(select).toList(),
    familiarity: club.tacticalFamiliarity,
    support: club.fanSupport,
    formation: (tactic?.formation ?? Formation.f442).name
        .substring(1)
        .split('')
        .join('-'),
    tactic: {
      'mentality': (tactic?.mentality ?? Mentality.balanced).name,
      'press': (tactic?.press ?? Press.medium).name,
      'tempo': (tactic?.tempo ?? Tempo.normal).name,
      'width': (tactic?.width ?? Width.normal).name,
      'passing': (tactic?.passing ?? Passing.mixed).name,
      'backLine': (tactic?.backLine ?? BackLine.normal).name,
    },
    takers: tactic == null
        ? {}
        : {
            'penalty': tactic.penaltyTaker.value,
            'corner': tactic.cornerTaker.value,
            'freeKick': tactic.freeKickTaker.value,
            'captain': tactic.captain.value,
          },
  );
}
