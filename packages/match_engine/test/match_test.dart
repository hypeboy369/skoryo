import 'package:match_engine/match_engine.dart';
import 'package:test/test.dart';

TeamSheet sheet(String prefix) {
  final squad = List.generate(
    20,
    (i) => EnginePlayer(
      '$prefix$i',
      i + 1,
      i == 0 ? 'GK' : 'MC',
      attributes: {'tackling': 65, 'dribbling': 60},
    ),
  );
  return TeamSheet(
    squad.take(11).toList(),
    squad.skip(11).toList(),
    takers: {'corner': '${prefix}3', 'penalty': '${prefix}9'},
  );
}

MatchEngine match() => MatchEngine(MatchSetup(sheet('h'), sheet('a'), 37));
void resume(MatchEngine m) {
  for (
    var i = 0;
    i <= EngineConfig.maxRestartTicks && m.state.phase != Phase.inPlay;
    i++
  ) {
    m.step();
  }
  expect(m.state.phase, Phase.inPlay);
}

void shoot(MatchEngine m, String player, Vec2 from, Vec2 direction) {
  m.physics.ball.position = from;
  m.control(player);
  expect(m.kick(player, direction, 38, shot: true), isTrue);
  m.step();
}

void main() {
  test('touchline, goal kick and corner assign side, spot and restart', () {
    final m = match();
    resume(m);
    shoot(m, 'h5', const Vec2(4, 33.8), const Vec2(0, 1));
    expect(m.state.phase, Phase.throwIn);
    expect(m.state.restartTeam, Team.away);
    expect(m.state.restartPoint.y, 34);
    final time = m.state.playTicks;
    resume(m);
    expect(m.state.playTicks, time);
    shoot(m, 'h5', const Vec2(52.2, 14), const Vec2(1, 0));
    expect(m.state.phase, Phase.goalKick);
    expect(m.state.restartTeam, Team.away);
    expect(m.state.restartPoint.x, 47);
    resume(m);
    shoot(m, 'a5', const Vec2(52.2, -15), const Vec2(1, 0));
    expect(m.state.phase, Phase.corner);
    expect(m.state.restartPoint.y, -34);
    expect(m.state.restartTeam, Team.home);
    resume(m);
    expect(m.lastTouch, 'h3');
  });
  test('goal credited with assist, kickoff to conceding side and own goal', () {
    final m = match();
    resume(m);
    m.control('h8');
    m.kick('h8', const Vec2(1, 0), 15);
    m.control('h9');
    shoot(m, 'h9', const Vec2(52.2, 0), const Vec2(1, 0));
    expect(m.state.homeGoals, 1);
    expect(m.state.restartTeam, Team.away);
    final goal = m.drainEvents().whereType<Goal>().single;
    expect(goal.player, 'h9');
    expect(goal.assist, 'h8');
    expect(goal.ownGoal, isFalse);
    expect(m.playerStats['h9']!.onTarget, 1);
    resume(m);
    shoot(m, 'a5', const Vec2(52.2, 0), const Vec2(1, 0));
    expect(m.drainEvents().whereType<Goal>().single.ownGoal, isTrue);
  });
  test('second yellow sends off player; foul in the box awards penalty', () {
    final m = match();
    resume(m);
    m.active['h9']!.position = const Vec2(42, 1);
    m.foul('a3', 'h9', card: Card.yellow);
    expect(m.state.phase, Phase.penalty);
    expect(m.state.restartPoint.x, 41.5);
    resume(m);
    expect(m.lastTouch, 'h9');
    m.foul('a3', 'h9', card: Card.yellow);
    expect(m.active.containsKey('a3'), isFalse);
    expect(m.drainEvents().whereType<RedCard>(), hasLength(1));
    expect(m.stats[Team.away]!.yellows, 2);
  });
  test('substitutions wait for stoppage, five max, injury replacement', () {
    final m = match();
    resume(m);
    m.injure('h0');
    for (var i = 0; i < 5; i++) {
      expect(
        m.applyCommand(Substitution(Team.home, 'h$i', 'h${11 + i}')),
        isTrue,
      );
    }
    expect(m.active.containsKey('h11'), isFalse);
    expect(m.applyCommand(const Substitution(Team.home, 'h5', 'h16')), isFalse);
    m.foul('h8', 'a8');
    m.step();
    expect(m.substitutions[Team.home], 5);
    expect(m.active.length, 22);
    expect(m.drainEvents().whereType<SubstitutionMade>(), hasLength(5));
  });
  test('clock counts 16200 live ticks, switches ends, finishes once', () {
    final m = match();
    int live = 0, steps = 0;
    while (!m.isFinished && steps++ < 30000) {
      if (m.state.phase == Phase.inPlay) live++;
      m.step();
    }
    expect(live, 16200);
    expect(m.state.minute, 90);
    expect(m.state.attackDirection(Team.home), -1);
    expect(m.result.home, m.state.homeGoals);
    m.step();
    final events = m.drainEvents();
    expect(events.whereType<HalfTime>(), hasLength(1));
    expect(events.whereType<FullTime>(), hasLength(1));
  });
  test('inactive offside flag and standalone second-last-defender rule', () {
    final m = match();
    resume(m);
    m.active['h9']!.position = const Vec2(51, 0);
    m.control('h8');
    expect(m.kick('h8', const Vec2(1, 0), 20, receiver: 'h9'), isTrue);
    expect(
      isOffside(
        receiver: const Vec2(-40, 0),
        ball: Vec2.zero,
        opponents: [const Vec2(-48, 0), const Vec2(-30, 0)],
        attackDirection: -1,
      ),
      isTrue,
    );
  });
  test('keeper saves a penalty and referee counts both the shot and miss', () {
    final m = match();
    resume(m);
    m.active['h9']!.position = const Vec2(44, 0);
    m.foul('a4', 'h9', card: Card.red);
    resume(m);
    m.recordSave('a0');
    expect(m.controller, 'a0');
    final events = m.drainEvents();
    expect(events.whereType<PenaltyAwarded>(), hasLength(1));
    expect(events.whereType<PenaltyMissed>(), hasLength(1));
    expect(events.whereType<Save>(), hasLength(1));
    expect(m.stats[Team.home]!.onTarget, 1);
    expect(m.stats[Team.away]!.saves, 1);
    expect(m.applyCommand(const Substitution(Team.away, 'a4', 'a15')), isFalse);
  });
  test('enabled offside stops a pass and assigns the defending free kick', () {
    final m = MatchEngine(
      MatchSetup(
        sheet('h'),
        sheet('a'),
        1,
        config: const EngineConfig(offsideEnabled: true),
      ),
    );
    resume(m);
    m.active['h9']!.position = const Vec2(50, 0);
    m.control('h8');
    expect(m.kick('h8', const Vec2(1, 0), 20, receiver: 'h9'), isFalse);
    expect(m.state.phase, Phase.freeKick);
    expect(m.state.restartTeam, Team.away);
    expect(m.stats[Team.home]!.offsides, 1);
  });
  test('stalled restart releases within five seconds and counts fallback', () {
    final m = match();
    for (final p in m.active.values) {
      p.position = const Vec2(1000, 0);
    }
    for (var i = 0; i < EngineConfig.maxRestartTicks; i++) {
      m.step();
    }
    expect(m.state.phase, Phase.inPlay);
    expect(m.state.forcedRestarts, 1);
    expect(m.state.playTicks, 0);
  });
  test(
    'tackle outcome sequence is reproducible; commands affect only their team',
    () {
      List<Tackle> trials() {
        final m = match();
        final outcomes = <Tackle>[];
        for (var i = 0; i < 32; i++) {
          resume(m);
          final defender = m.active.keys.firstWhere((id) => id.startsWith('a'));
          m.control('h5');
          outcomes.add(m.resolveTackle(defender, 'h5'));
        }
        expect(m.applyCommand(const ApplyMoraleDelta(Team.home, 100)), isTrue);
        expect(m.morale['h5'], 100);
        expect(m.morale['a5'], 50);
        m.applyCommand(const ChangeTactic(Team.home, {'tempo': 'fast'}));
        m.applyCommand(const QuickShout(Team.home, Shout.wide));
        expect(m.tactics[Team.home], {'tempo': 'fast', 'shout': 'wide'});
        return outcomes;
      }

      final outcomes = trials();
      expect(trials(), outcomes);
      expect(outcomes.toSet(), containsAll(Tackle.values));
    },
  );
}
