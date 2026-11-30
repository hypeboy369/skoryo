import 'dart:convert';
import 'dart:io';
import 'package:game_core/game_core.dart';
import 'package:match_engine/match_engine.dart';
import 'package:test/test.dart';

void main() {
  final sources = {
    for (final key in DataPack.files)
      key: File('../app/assets/data/default_tr/$key.json').readAsStringSync(),
  };
  final pack = DataPack.load(sources).pack!;
  test(
    'default pack builds two playable divisions and one cup deterministically',
    () {
      final world = WorldGenerator(42, pack).generate();
      expect(
        jsonEncode(world.toJson()),
        jsonEncode(WorldGenerator(42, pack).generate().toJson()),
      );
      expect(
        world.clubs.first.squad.first.attributes,
        isNot(
          WorldGenerator(
            43,
            pack,
          ).generate().clubs.first.squad.first.attributes,
        ),
      );
      expect(world.competitions.map((c) => c.members.length), [18, 18, 36]);
      double average(Competition l) {
        final players = world.clubs
            .where((c) => l.members.contains(c.id))
            .expand((c) => c.squad);
        return players.fold<int>(
              0,
              (n, p) => n + p.attributes.overall(p.position),
            ) /
            players.length;
      }

      expect(
        average(world.competitions[0]),
        greaterThan(average(world.competitions[1])),
      );
      for (final c in world.clubs) {
        expect(c.squad.length, inInclusiveRange(24, 26));
        expect(c.squad.map((p) => p.name).toSet(), hasLength(c.squad.length));
        expect(c.lineup!.starters, hasLength(11));
        expect(
          c.squad.take(11).map((p) => p.position),
          WorldGenerator.positions.take(11),
        );
      }
      expect(SaveCodec.decode(SaveCodec.encode(world)).world, world);
    },
  );
  test(
    'generated clubs enter the match engine with their selected lineups',
    () {
      final w = WorldGenerator(9, pack).generate();
      final setup = MatchSetup(
        teamSheetFor(w.clubs[0]),
        teamSheetFor(w.clubs[1]),
        w.seed,
      );
      final engine = MatchEngine(setup);
      expect(
        engine.active.keys,
        containsAll(w.clubs.first.lineup!.starters.map((p) => p.value)),
      );
      for (var i = 0; i < 20000 && !engine.isFinished; i++) {
        engine.step();
      }
      expect(engine.isFinished, isTrue);
      expect(engine.state.minute, 90);
    },
  );
  test('pack reports malformed IDs, names, colors and promotion rules', () {
    final clubs = (jsonDecode(sources['clubs']!) as List<Object?>).cast<Json>();
    clubs.first.remove('id');
    clubs.first['name'] = clubs.last['name'];
    clubs.first['primary'] = 'red';
    final leagues = (jsonDecode(sources['competitions']!) as List<Object?>)
        .cast<Json>();
    leagues.first['relegate'] = 6;
    final result = DataPack.load({
      ...sources,
      'clubs': jsonEncode(clubs),
      'competitions': jsonEncode(leagues),
    });
    expect(result.pack, isNull);
    for (final key in ['id:', 'name:', 'color', 'promotion']) {
      expect(result.errors.join(' '), contains(key));
    }
  });
  test('name overrides preserve slots, ratings and untouched players', () {
    final edited = DataPack.load({
      ...sources,
      'overrides/names': jsonEncode({
        'clubs': {
          'c01': {'name': 'Test Club', 'shortName': 'TC'},
        },
        'players': {'c01-1': 'Test Player'},
      }),
    }).pack!;
    final before = WorldGenerator(31, pack).generate(),
        after = WorldGenerator(31, edited).generate();
    final a = before.clubs.first, b = after.clubs.first;
    expect(b.name, 'Test Club');
    expect(b.squad.first.name, 'Test Player');
    expect(
      b.copyWith(
        name: a.name,
        shortName: a.shortName,
        squad: [
          b.squad.first.copyWith(name: a.squad.first.name),
          ...b.squad.skip(1),
        ],
      ),
      a,
    );
    expect(after.clubs.skip(1), before.clubs.skip(1));
  });
}
