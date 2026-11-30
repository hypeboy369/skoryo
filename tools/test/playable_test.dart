import 'dart:convert';
import 'dart:io';
import 'package:game_core/game_core.dart';
import 'package:match_engine/match_engine.dart';
import 'package:test/test.dart';
import '../bin/sim_match.dart' show sampleTeam;

World newCareer() {
  final pack = DataPack.load({
    for (final key in DataPack.files)
      key: File('../app/assets/data/default_tr/$key.json').readAsStringSync(),
  }).pack!;
  final world = WorldGenerator(17, pack).generate();
  return startCareer(world, 'Test', world.clubs.first.id);
}

void main() {
  test(
    'live frames and gzip replay retain identities, coordinates, scores and events',
    () {
      final timer = Stopwatch()..start();
      final source = LiveEngineSource(
        FootballMatch(MatchSetup(sampleTeam('h'), sampleTeam('a'), 15)),
      );
      final recorded = MatchReplay.record(source),
          bytes = recorded.encode(),
          decoded = MatchReplay.decode(bytes);
      expect(bytes.length, lessThan(250000));
      expect(decoded.header, recorded.header);
      expect(decoded.events, recorded.events);
      expect(decoded.frames.length, recorded.frames.length);
      for (var i = 0; i < recorded.frames.length; i++) {
        final a = recorded.frames[i], b = decoded.frames[i];
        expect(
          [a.tick, a.home, a.away, a.owner],
          [b.tick, b.home, b.away, b.owner],
        );
        for (final e in a.positions.entries) {
          if ((e.value - b.positions[e.key]!).length > .012) {
            fail('Quantization drift at ${a.tick}');
          }
        }
      }
      final playback = ReplaySource(decoded);
      for (var i = 0; i < 3; i++) {
        playback.step();
      }
      final first = decoded.frames.first.positions['']!,
          next = decoded.frames[1].positions['']!;
      expect(
        (playback.frame.positions['']! - (first + (next - first) * .5)).length,
        lessThan(.001),
      );
      stdout.writeln(
        'Replay: ${bytes.length} bytes, ${recorded.frames.length} frames; round trip and comparisons ${timer.elapsedMilliseconds} ms',
      );
    },
  );
  test(
    'each club has 17 home and 17 away dates and every pairing occurs twice',
    () {
      final w = newCareer();
      for (final l in w.competitions.where(
        (c) => c.kind == CompetitionKind.league,
      )) {
        final list = w.season.fixtures.where((f) => f.competition == l.id);
        for (final team in l.members) {
          final matches = list.where((f) => f.home == team || f.away == team);
          expect(matches.map((f) => f.date).toSet().length, 34);
          expect(
            matches
                .where((f) => f.home == team)
                .map((f) => f.away)
                .toSet()
                .length,
            17,
          );
          expect(
            matches
                .where((f) => f.away == team)
                .map((f) => f.home)
                .toSet()
                .length,
            17,
          );
        }
      }
    },
  );
  test(
    'three match days stop, commit once and restore all management choices',
    () {
      var w = newCareer();
      w = w.selectSponsor(1).setTicket(2).savePreset('A').answerPress(0);
      for (var i = 0; i < 3; i++) {
        while (w.date != w.nextMatch!.date) {
          w = w.advanceDay();
        }
        expect(w.advanceDay(), same(w));
        w = w.advanceDay(userResult: MatchSummary(homeGoals: 2, awayGoals: 1));
        w = SaveCodec.decode(SaveCodec.encode(w)).world;
      }
      expect(
        w.table(w.division).firstWhere((r) => r.club == w.manager.club).played,
        3,
      );
      expect(w.ticketLevel, 2);
      expect((w.office['presets'] as Json).containsKey('A'), isTrue);
      expect((w.office['weeks'] as List<Object?>).length, lessThanOrEqualTo(8));
    },
  );
  test(
    'valid default XIs, substitutions, weekly press limit and neutral delegation',
    () {
      var w = newCareer();
      for (final c in w.clubs) {
        final line = bestLineup(c);
        expect(validLineup(c.copyWith(lineup: () => line)), isTrue);
        expect([
          for (final id in line.starters)
            c.squad.firstWhere((p) => p.id == id).position,
        ], formationSlots(Formation.f442));
      }
      final neutral = w.answerPress(3);
      expect(neutral.managed, w.managed);
      w = neutral.advanceDay().answerPress(1).advanceDay();
      expect(w.pressAvailable, isFalse);
      expect(w.office['pledge'], true);
    },
  );
  test('localized question banks use shared keys and three mapped answers', () {
    List<Json> read(String l) =>
        (jsonDecode(
                  File(
                    '../app/assets/content/press_$l.json',
                  ).readAsStringSync(),
                )
                as List<Object?>)
            .cast<Json>();
    final tr = read('tr'), en = read('en');
    expect(tr.map((a) => a['id']), en.map((a) => a['id']));
    expect(tr.length, greaterThanOrEqualTo(40));
    for (final q in [...tr, ...en]) {
      final answers = (q['answers'] as List<Object?>).cast<Json>();
      expect(answers.map((a) => a['tone']), [0, 1, 2]);
      expect(
        answers.every((a) => a['effect'] is String && a['text'] is String),
        isTrue,
      );
    }
  });
}
