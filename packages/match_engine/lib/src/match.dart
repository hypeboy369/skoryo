import 'dart:math' as math;
import 'rng.dart';
import 'physics.dart';
part 'events.dart';
part 'brain.dart';

enum Team {
  home,
  away;

  Team get other => this == home ? away : home;
}

enum Phase {
  preKickoff,
  inPlay,
  goalPause,
  throwIn,
  goalKick,
  corner,
  freeKick,
  penalty,
  halfTime,
  fullTime,
}

enum Tackle { won, miss, foul }

enum Card { none, yellow, red }

enum Shout { press, hold, wide, retreat }

class EnginePlayer {
  EnginePlayer(
    this.id,
    this.number,
    this.position, {
    required Map<String, int> attributes,
    this.fitness = 100,
    this.morale = 50,
    this.positionFit = 1,
  }) : attributes = Map.unmodifiable(attributes) {
    if (id.isEmpty ||
        number < 1 ||
        number > 99 ||
        attributes.values.any((n) => n < 1 || n > 99) ||
        fitness < 0 ||
        fitness > 100 ||
        morale < 0 ||
        morale > 100) {
      throw ArgumentError('Invalid player');
    }
  }
  final double positionFit;
  final String id, position;
  final int number, fitness, morale;
  final Map<String, int> attributes;
  int rating(String key) => attributes[key] ?? 50;
}

class TeamSheet {
  TeamSheet(
    List<EnginePlayer> starters,
    List<EnginePlayer> bench, {
    this.formation = '4-4-2',
    this.familiarity = 100,
    this.support = 50,
    Map<String, String> tactic = const {},
    Map<String, String> takers = const {},
  }) : starters = List.unmodifiable(starters),
       bench = List.unmodifiable(bench),
       tactic = Map.unmodifiable(tactic),
       takers = Map.unmodifiable(takers) {
    if (starters.length != 11 ||
        bench.length != 9 ||
        [...starters, ...bench].map((p) => p.id).toSet().length != 20) {
      throw ArgumentError('Expected 11 starters and 9 distinct substitutes');
    }
  }
  final List<EnginePlayer> starters, bench;
  final int familiarity, support;
  final String formation;
  final Map<String, String> tactic, takers;
}

class MatchSetup {
  MatchSetup(
    this.home,
    this.away,
    this.seed, {
    this.config = const EngineConfig(),
  }) {
    if ([
          ...home.starters,
          ...home.bench,
          ...away.starters,
          ...away.bench,
        ].map((p) => p.id).toSet().length !=
        40) {
      throw ArgumentError('Player ids must be unique across teams');
    }
  }
  final TeamSheet home, away;
  final int seed;
  final EngineConfig config;
}

class MatchStats {
  double passDistance = 0;
  int highRecoveries = 0;
  int controlTicks = 0,
      shots = 0,
      onTarget = 0,
      passes = 0,
      completedPasses = 0,
      recoveries = 0,
      fouls = 0,
      corners = 0,
      offsides = 0,
      yellows = 0,
      reds = 0,
      saves = 0;
}

class MatchState {
  Phase phase = Phase.preKickoff;
  int half = 1, playTicks = 0, homeGoals = 0, awayGoals = 0, forcedRestarts = 0;
  Team restartTeam = Team.home;
  Vec2 restartPoint = Vec2.zero;
  int get minute => (half - 1) * 45 + playTicks * 45 ~/ EngineConfig.halfTicks;
  int attackDirection(Team team) =>
      (team == Team.home ? 1 : -1) * (half == 1 ? 1 : -1);
}

bool isOffside({
  required Vec2 receiver,
  required Vec2 ball,
  required Iterable<Vec2> opponents,
  required int attackDirection,
}) {
  final lines = opponents.map((p) => p.x * attackDirection).toList()
    ..sort((a, b) => b.compareTo(a));
  final x = receiver.x * attackDirection;
  return lines.length >= 2 &&
      x > 0 &&
      x > ball.x * attackDirection &&
      x > lines[1];
}

class MatchEngine {
  MatchEngine(this.setup) : _random = Rng(setup.seed).fork('referee') {
    for (final team in Team.values) {
      final sheet = _sheet(team);
      tactics[team] = Map.of(sheet.tactic);
      for (final p in [...sheet.starters, ...sheet.bench]) {
        _roster[p.id] = p;
        _team[p.id] = team;
        morale[p.id] = p.morale;
        fitness[p.id] = p.fitness.toDouble();
        playerStats[p.id] = MatchStats();
      }
      final sign = state.attackDirection(team);
      active[sheet.starters.first.id] = Disc.player(
        Vec2(-sign * (Pitch.halfX - 3), 0),
      );
      final lines = sheet.formation.split('-').map(int.tryParse).toList();
      if (lines.isEmpty ||
          lines.any((n) => n == null || n < 1) ||
          lines.fold<int>(0, (total, n) => total + n!) != 10) {
        throw ArgumentError('Invalid formation');
      }
      var slot = 1;
      for (var line = 0; line < lines.length; line++) {
        final count = lines[line]!;
        final x = -Pitch.halfX + (line + 1) * Pitch.halfX / (lines.length + 1);
        for (var i = 0; i < count; i++) {
          final y = (i + 1) * EngineConfig.width / (count + 1) - Pitch.halfY;
          active[sheet.starters[slot++].id] = Disc.player(
            Vec2(sign * x, sign * y),
          );
        }
      }
    }
    physics = PhysicsWorld(Disc.ball(Vec2.zero), active.values.toList());
  }
  double rating(String id, String key) {
    final p = _roster[id]!, team = _team[id]!, sheet = _sheet(team);
    final physical = key == 'pace' || key == 'strength' || key == 'stamina';
    final floor = physical ? 0.70 : .90;
    return p.rating(key) *
        p.positionFit *
        (floor + (1 - floor) * fitness[id]! / 100) *
        (.95 + .10 * morale[id]! / 100) *
        (.92 + .08 * sheet.familiarity / 100) *
        (team == Team.home && setup.config.homeAdvantage
            ? 1.01 + .02 * sheet.support / 100
            : 1);
  }

  final fitness = <String, double>{};
  final MatchSetup setup;
  final state = MatchState();
  final Rng _random;
  final Map<String, EnginePlayer> _roster = {};
  final Map<String, Team> _team = {};
  final Map<String, Disc> active = {};
  final playerStats = <String, MatchStats>{};
  final stats = {for (final t in Team.values) t: MatchStats()};
  final _used = <String>{}, _booked = <String>{}, _injured = <String>{};
  final _queued = <Substitution>[];
  final tactics = <Team, Map<String, String>>{}, morale = <String, int>{};
  final substitutions = {Team.home: 0, Team.away: 0};
  final _events = <MatchEvent>[];
  late final PhysicsWorld physics;
  String? controller, lastTouch, _passer, _assist, _shot;
  bool _penaltyShot = false;
  final _shoutTicks = <Team, int>{};
  int _wait = 0;
  TeamSheet _sheet(Team t) => t == Team.home ? setup.home : setup.away;
  bool get isFinished => state.phase == Phase.fullTime;
  ({int home, int away}) get result {
    if (!isFinished) throw StateError('Match in progress');
    return (home: state.homeGoals, away: state.awayGoals);
  }

  List<MatchEvent> drainEvents() {
    final list = List.of(_events);
    _events.clear();
    return list;
  }

  void _count(String id, void Function(MatchStats) update) {
    update(playerStats[id]!);
    update(stats[_team[id]]!);
  }

  void control(String id) {
    if (state.phase != Phase.inPlay || !active.containsKey(id)) return;
    final passer = _passer;
    if (passer != null && passer != id && _team[passer] == _team[id]) {
      _count(passer, (s) => s.completedPasses++);
      _assist = passer;
    }
    if (lastTouch != null && _team[lastTouch] != _team[id]) _assist = null;
    if (_shot != null && _shot != id) {
      if (_penaltyShot) _events.add(PenaltyMissed(state.minute, _shot));
      _shot = null;
      _penaltyShot = false;
    }
    _passer = null;
    controller = id;
    lastTouch = id;
  }

  bool kick(
    String id,
    Vec2 direction,
    double speed, {
    bool shot = false,
    String? receiver,
  }) {
    if (state.phase != Phase.inPlay ||
        controller != id ||
        !active.containsKey(id)) {
      return false;
    }
    final team = _team[id]!;
    if (receiver != null &&
        (!active.containsKey(receiver) || _team[receiver] != team)) {
      return false;
    }
    if (receiver != null &&
        setup.config.offsideEnabled &&
        isOffside(
          receiver: active[receiver]!.position,
          ball: physics.ball.position,
          opponents: active.entries
              .where((e) => _team[e.key] != team)
              .map((e) => e.value.position),
          attackDirection: state.attackDirection(team),
        )) {
      _events.add(Offside(state.minute, receiver));
      _count(receiver, (s) => s.offsides++);
      _restart(Phase.freeKick, team.other, active[receiver]!.position);
      return false;
    }
    controller = null;
    lastTouch = id;
    _shot = shot ? id : null;
    _passer = shot ? null : id;
    if (shot) {
      _count(id, (s) => s.shots++);
    } else {
      _count(id, (s) => s.passes++);
    }
    applyKick(physics.ball, direction, speed);
    return true;
  }

  void recordSave(String id) {
    if (_shot == null ||
        !active.containsKey(id) ||
        _team[id] == _team[_shot] ||
        state.phase != Phase.inPlay) {
      return;
    }
    if (_penaltyShot) _events.add(PenaltyMissed(state.minute, _shot));
    _penaltyShot = false;
    _onTarget();
    _events.add(Save(state.minute, id));
    _count(id, (s) => s.saves++);
    control(id);
  }

  void _onTarget() {
    final shot = _shot;
    if (shot != null) {
      _count(shot, (s) => s.onTarget++);
      _events.add(ShotOnTarget(state.minute, shot));
      _shot = null;
    }
  }

  void _restart(Phase phase, Team team, Vec2 spot) {
    _penaltyShot = false;
    state.phase = phase;
    state.restartTeam = team;
    state.restartPoint = spot;
    _wait = 0;
    controller = null;
    _passer = null;
    _assist = null;
    _shot = null;
    physics.ball.position = spot;
    physics.ball.velocity = Vec2.zero;
    for (final p in active.values) {
      p.velocity = Vec2.zero;
    }
  }

  String? _taker() {
    final team = state.restartTeam, phase = state.phase;
    final preferred = _sheet(team).takers[phase.name];
    if (preferred != null &&
        active.containsKey(preferred) &&
        _team[preferred] == team) {
      return preferred;
    }
    String? best;
    var distance = double.infinity;
    for (final e in active.entries) {
      if (_team[e.key] != team) continue;
      final d = (e.value.position - state.restartPoint).length;
      if (d < distance) {
        distance = d;
        best = e.key;
      }
    }
    return best;
  }

  void _deadBall() {
    _applySubs();
    if (state.phase == Phase.halfTime) {
      if (++_wait < EngineConfig.restartDelay) return;
      state.half = 2;
      state.playTicks = 0;
      for (final p in active.values) {
        p.position = p.position * (-1);
      }
      _restart(Phase.preKickoff, Team.away, Vec2.zero);
      return;
    }
    final id = _taker();
    _wait++;
    if (id == null) {
      if (_wait >= EngineConfig.maxRestartTicks) {
        state.phase = Phase.fullTime;
        _events.add(FullTime(state.minute));
      }
      return;
    }
    final spot = state.restartPoint;
    for (final e in active.entries) {
      final p = e.value, offset = p.position - spot;
      if (e.key == id) {
        p.position = p.position + (spot - p.position).limited(1.5);
      } else if (offset.length < EngineConfig.centreRadius) {
        final away = offset.length == 0
            ? Vec2(state.attackDirection(_team[e.key]!).toDouble(), 0)
            : offset * (1 / offset.length);
        p.position =
            p.position +
            (spot + away * EngineConfig.centreRadius - p.position).limited(1.5);
      }
    }
    if (_wait < EngineConfig.restartDelay) return;
    if ((active[id]!.position - spot).length > 1 &&
        _wait < EngineConfig.maxRestartTicks) {
      return;
    }
    if (_wait >= EngineConfig.maxRestartTicks) state.forcedRestarts++;
    final direction = state.attackDirection(state.restartTeam).toDouble(),
        phase = state.phase;
    final inward = Vec2(
      phase == Phase.corner ? -direction : direction,
      spot.y == 0 ? 0 : -spot.y.sign,
    );
    final n = inward * (1 / inward.length);
    active[id]!.position =
        spot - n * (EngineConfig.ballRadius + EngineConfig.playerRadius + .01);
    state.phase = Phase.inPlay;
    lastTouch = id;
    if (phase == Phase.corner) playerStats[id]!.corners++;
    if (phase == Phase.preKickoff || phase == Phase.goalPause) {
      _events.add(KickOff(state.minute, id));
    }
    if (phase == Phase.penalty) {
      _penaltyShot = true;
      _shot = id;
      _count(id, (s) => s.shots++);
    }
    applyKick(
      physics.ball,
      n,
      phase == Phase.penalty ? EngineConfig.maxShot : EngineConfig.minPass,
    );
  }

  void step() {
    if (isFinished) return;
    if (state.phase != Phase.inPlay) {
      _deadBall();
      return;
    }
    if (controller != null) _count(controller!, (s) => s.controlTicks++);
    final crossing = physics.step();
    final touched = physics.lastBallContact;
    if (touched != null) {
      final id = active.entries
          .firstWhere((e) => identical(e.value, touched))
          .key;
      if (lastTouch != id) {
        if (_shot != null &&
            _team[_shot] != _team[id] &&
            _roster[id]!.position.toLowerCase() == 'gk') {
          recordSave(id);
        } else {
          control(id);
        }
      }
    }
    for (final team in Team.values) {
      final remaining = _shoutTicks[team];
      if (remaining == null) continue;
      if (remaining <= 1) {
        _shoutTicks.remove(team);
        tactics[team]!.remove('shout');
      } else {
        _shoutTicks[team] = remaining - 1;
      }
    }
    state.playTicks++;
    if (crossing != null) _boundary(crossing);
    if (state.playTicks >= EngineConfig.halfTicks) {
      if (state.half == 1) {
        _restart(Phase.halfTime, Team.away, Vec2.zero);
        _events.add(HalfTime(45));
      } else {
        state.phase = Phase.fullTime;
        _events.add(FullTime(90));
      }
    }
  }

  void _boundary(Crossing c) {
    final last = _team[lastTouch] ?? state.restartTeam;
    final attacker = state.attackDirection(Team.home) == c.side
        ? Team.home
        : Team.away;
    if (c.kind == Boundary.goal) {
      if (attacker == Team.home) {
        state.homeGoals++;
      } else {
        state.awayGoals++;
      }
      if (last == attacker) _onTarget();
      _events.add(
        Goal(
          state.minute,
          lastTouch,
          attacker,
          last != attacker,
          last == attacker ? _assist : null,
        ),
      );
      _restart(Phase.goalPause, attacker.other, Vec2.zero);
      return;
    }
    if (_penaltyShot) _events.add(PenaltyMissed(state.minute, _shot));
    if (_shot != null) _events.add(ShotOffTarget(state.minute, _shot));
    if (c.kind == Boundary.touchline) {
      _restart(Phase.throwIn, last.other, c.point);
      return;
    }
    if (last == attacker) {
      _restart(
        Phase.goalKick,
        attacker.other,
        Vec2(c.side * (Pitch.halfX - 5.5), c.point.y.sign * 5.5),
      );
    } else {
      stats[attacker]!.corners++;
      _events.add(Corner(state.minute, null, attacker));
      _restart(
        Phase.corner,
        attacker,
        Vec2(c.side * Pitch.halfX, c.point.y.sign * Pitch.halfY),
      );
    }
  }

  void _remove(String id) {
    physics.players.remove(active.remove(id));
    if (controller == id) controller = null;
  }

  void injure(String id) {
    if (isFinished || !active.containsKey(id)) return;
    _injured.add(id);
    _events.add(Injury(state.minute, id));
    _remove(id);
  }

  Tackle resolveTackle(String tackler, String carrier) {
    if (controller != carrier ||
        !active.containsKey(tackler) ||
        _team[tackler] == _team[carrier]) {
      throw StateError('Invalid tackle');
    }
    final roll = _random.nextDouble(),
        delta =
            ((rating(tackler, 'tackling') - rating(carrier, 'dribbling')) *
                    .75 +
                (rating(tackler, 'strength') - rating(carrier, 'strength')) *
                    .25) /
            100;
    if (roll < .42 + delta * .5) {
      control(tackler);
      _count(tackler, (s) => s.recoveries++);
      return Tackle.won;
    }
    if (roll > .83 + delta * .2) {
      final severity = _random.nextDouble();
      foul(
        tackler,
        carrier,
        card: severity > .96
            ? Card.red
            : severity > .55
            ? Card.yellow
            : Card.none,
      );
      return Tackle.foul;
    }
    return Tackle.miss;
  }

  void foul(String offender, String victim, {Card card = Card.none}) {
    if (state.phase != Phase.inPlay ||
        !active.containsKey(offender) ||
        !active.containsKey(victim) ||
        _team[offender] == _team[victim]) {
      throw StateError('Invalid foul');
    }
    final team = _team[victim]!,
        dir = state.attackDirection(team),
        spot = active[victim]!.position;
    _events.add(Foul(state.minute, offender));
    _count(offender, (s) => s.fouls++);
    if (card == Card.yellow) {
      _events.add(YellowCard(state.minute, offender));
      _count(offender, (s) => s.yellows++);
      if (!_booked.add(offender)) card = Card.red;
    }
    if (card == Card.red) {
      _events.add(RedCard(state.minute, offender));
      _count(offender, (s) => s.reds++);
      _remove(offender);
      _used.add(offender);
    }
    final penalty = Pitch.penaltyArea(spot, dir);
    if (penalty) _events.add(PenaltyAwarded(state.minute, victim));
    _restart(
      penalty ? Phase.penalty : Phase.freeKick,
      team,
      penalty ? Vec2(dir * (Pitch.halfX - EngineConfig.penaltySpot), 0) : spot,
    );
  }

  bool applyCommand(MatchCommand command) {
    if (isFinished) return false;
    final t = command.team;
    switch (command) {
      case Substitution(:final outId, :final inId):
        if (_team[outId] != t ||
            (!active.containsKey(outId) && !_injured.contains(outId)) ||
            !_sheet(t).bench.any((p) => p.id == inId) ||
            _used.contains(inId) ||
            _queued.any((c) => c.inId == inId || c.outId == outId) ||
            substitutions[t]! + _queued.where((c) => c.team == t).length >=
                EngineConfig.substitutions) {
          return false;
        }
        _queued.add(command);
      case ChangeTactic(:final settings):
        tactics[t] = Map.of(settings);
      case QuickShout(:final shout):
        tactics[t]!['shout'] = shout.name;
        _shoutTicks[t] = 60 * EngineConfig.tickRate;
      case ApplyMoraleDelta(:final delta):
        for (final id in active.keys.where((id) => _team[id] == t)) {
          morale[id] = (morale[id]! + delta).clamp(0, 100);
        }
    }
    return true;
  }

  void _applySubs() {
    for (final c in _queued) {
      if (!active.containsKey(c.outId) && !_injured.contains(c.outId)) continue;
      final pos = active[c.outId]?.position ?? Vec2.zero;
      _remove(c.outId);
      _injured.remove(c.outId);
      _used.addAll([c.inId, c.outId]);
      final p = Disc.player(pos);
      active[c.inId] = p;
      physics.players.add(p);
      substitutions[c.team] = substitutions[c.team]! + 1;
      _events.add(SubstitutionMade(state.minute, c.inId, c.outId));
    }
    _queued.clear();
  }
}
