part of 'match.dart';

/// Autonomous driver. The referee can also be stepped independently by scripts.
class FootballMatch {
  FootballMatch(MatchSetup setup)
    : engine = MatchEngine(setup),
      rng = Rng(setup.seed).fork('football') {
    for (final e in engine.active.entries) {
      final sign = engine.state.attackDirection(engine._team[e.key]!);
      anchors[e.key] = e.value.position * sign.toDouble();
    }
  }
  final MatchEngine engine;
  final Rng rng;
  final anchors = <String, Vec2>{};
  Map<String, double> get fitness => engine.fitness;
  final _paces = <String, int>{};
  Vec2? _lastHeading;
  String? _carriedBy;
  final _targets = <String, Vec2>{};
  final _nextTackle = <String, int>{};
  int ticks = 0, _nextChoice = 0, _lastKick = -100;
  String? _kicker;
  double rating(String id, String key) => engine.rating(id, key);
  double playerRating(String id) {
    final s = engine.playerStats[id]!;
    return (6 +
            s.completedPasses * .04 +
            s.onTarget * .35 +
            s.recoveries * .12 +
            s.saves * .4 -
            s.reds * 2 -
            s.fouls * .1)
        .clamp(1.0, 10.0);
  }

  void step() {
    if (engine.isFinished) return;
    ticks++;
    if (engine.state.phase == Phase.inPlay) {
      if (ticks % 6 == 0) _think();
      for (final e in engine.active.entries) {
        final t = _targets[e.key];
        if (t == null) continue;
        final pace = _paces[e.key] ?? 50;
        final speed =
            EngineConfig.playerSpeed(pace) *
            (engine.controller == e.key ? 0.85 : 1);
        steer(e.value, ((t - e.value.position) * 2).limited(speed), pace);
      }
      final carrier = engine.controller;
      if (carrier != null) {
        final p = engine.active[carrier]!;
        final heading = p.velocity.length > .3
            ? p.velocity * (1 / p.velocity.length)
            : Vec2(
                engine.state.attackDirection(engine._team[carrier]!).toDouble(),
                0,
              );
        if (_carriedBy == carrier &&
            _lastHeading != null &&
            heading.x * _lastHeading!.x + heading.y * _lastHeading!.y < -.3 &&
            rng.chance(
              (100 - rating(carrier, 'dribbling')).clamp(0, 100) / 100,
            )) {
          engine.controller = null;
        }
        _carriedBy = carrier;
        _lastHeading = heading;
        final desired = p.position + heading * 2.1;
        engine.physics.ball.velocity =
            p.velocity + (desired - engine.physics.ball.position) * 15;
      }
    }
    final previous = engine.state.phase;
    engine.step();
    if (previous != Phase.inPlay && engine.state.phase == Phase.inPlay) {
      final taker = engine.lastTouch;
      if (taker != null &&
          (previous == Phase.corner ||
              previous == Phase.freeKick ||
              previous == Phase.goalKick)) {
        final dir = engine.state.attackDirection(engine._team[taker]!);
        final spot = engine.physics.ball.position;
        final close =
            previous == Phase.freeKick && Pitch.halfX - spot.x * dir < 25;
        final dest = previous == Phase.corner
            ? Vec2(dir * 42, rng.normal(0, 3))
            : close
            ? Vec2(dir * Pitch.halfX, rng.normal(0, 2))
            : Vec2(spot.x + dir * 21, spot.y * .5);
        applyKick(
          engine.physics.ball,
          dest - spot,
          close ? EngineConfig.maxShot : 27,
        );
        if (close) {
          engine._shot = taker;
          engine._count(taker, (s) => s.shots++);
        }
      }
      _kicker = engine.lastTouch;
      _lastKick = ticks;
      _nextChoice = ticks + 18;
    }
  }

  void _think() {
    final ball = engine.physics.ball, pos = ball.position;
    final future = pos + ball.velocity * .25;
    final active = engine.active;
    String? candidate;
    var nearest = double.infinity;
    for (final e in active.entries) {
      if (e.key == _kicker && ticks - _lastKick < 18) continue;
      final distance = (e.value.position - pos).length;
      if (distance < nearest) {
        nearest = distance;
        candidate = e.key;
      }
    }
    if (engine.controller == null &&
        candidate != null &&
        nearest < (1.7 + rating(candidate, 'dribbling') * .014) &&
        (ball.velocity.length < 24 || rng.chance(.45))) {
      if (engine._shot != null &&
          engine._roster[candidate]!.position == 'gk' &&
          engine._team[engine._shot] != engine._team[candidate]) {
        engine.recordSave(candidate);
        if (rng.chance(
          (1 - rating(candidate, 'handling') / 110).clamp(0, 1) * .35,
        )) {
          engine.controller = null;
          applyKick(
            ball,
            Vec2(
              engine.state.attackDirection(engine._team[candidate]!).toDouble(),
              pos.y < 0 ? -2 : 2,
            ),
            12,
          );
        }
      } else {
        engine.control(candidate);
      }
      _nextChoice = ticks + 12;
    }
    final carrier = engine.controller;
    for (final team in Team.values) {
      final dir = engine.state.attackDirection(team),
          tactic = engine.tactics[team]!;
      final owns = carrier != null && engine._team[carrier] == team;
      final pressing = tactic['shout'] == 'press' || tactic['press'] == 'high';
      final spread = tactic['width'] == 'wide' || tactic['shout'] == 'wide'
          ? 1.2
          : tactic['width'] == 'narrow'
          ? 0.78
          : 1.0;
      final members = active.keys
          .where((id) => engine._team[id] == team)
          .toList();
      final chasers =
          members
              .where((id) => engine._roster[id]!.position.toLowerCase() != 'gk')
              .toList()
            ..sort(
              (a, b) => (active[a]!.position - future).length.compareTo(
                (active[b]!.position - future).length,
              ),
            );
      for (final id in members) {
        final p = active[id]!,
            anchor = anchors.putIfAbsent(id, () => p.position * dir.toDouble());
        final gk = engine._roster[id]!.position.toLowerCase() == 'gk';
        final press =
            chasers.firstOrNull == id ||
            (pressing &&
                chasers.length > 1 &&
                chasers[1] == id &&
                (p.position - future).length < 12 &&
                fitness[id]! > 60);
        Vec2 target;
        if (gk) {
          final reactions = rating(id, 'reflexes');
          final committed =
              engine._shot != null &&
              ticks - _lastKick < (28 - reactions * .22).round();
          target = committed
              ? p.position
              : Vec2(
                  dir * (-47 + (pos.x * dir + 52) / 35),
                  (pos.y * .65).clamp(-8.0, 8.0),
                );
        } else if (id == carrier) {
          target = Vec2(dir * 51, p.position.y * .22);
        } else if (!owns && press) {
          target =
              pos + ball.velocity * (.10 + rating(id, 'positioning') * .003);
        } else {
          final mentality = switch (tactic['mentality']) {
            'attacking' || 'veryAttacking' => 5,
            'defensive' || 'veryDefensive' => -5,
            _ => 0,
          };
          final line = tactic['backLine'] == 'high'
              ? 5
              : tactic['backLine'] == 'deep'
              ? -5
              : 0;
          final shift =
              (tactic['shout'] == 'retreat' ? -8 : 0) +
              pos.x * dir * .55 +
              (owns ? 33 : 12) +
              mentality +
              line;
          target = Vec2(
            dir * (anchor.x + shift).clamp(-48.0, 46.0),
            (anchor.y * spread + pos.y * .22).clamp(-31.0, 31.0),
          );
        }
        if (!gk && id != carrier) {
          for (final other in members) {
            if (other == id) continue;
            final gap = p.position - active[other]!.position;
            if (gap.length > 0 && gap.length < 3.5) {
              target = target + gap * (1 / gap.length);
            }
          }
        }
        _paces[id] = rating(id, 'pace').round();
        _targets[id] = target;
        fitness[id] =
            (fitness[id]! -
                    p.velocity.length *
                        .0013 *
                        (pressing ? 1.4 : 1.0) *
                        (1.45 - engine._roster[id]!.rating('stamina') / 110))
                .clamp(0.0, 100.0);
        if (!owns &&
            carrier != null &&
            press &&
            engine.controller == carrier &&
            (p.position - active[carrier]!.position).length < 2.7 &&
            ticks >= (_nextTackle[id] ?? 0)) {
          _nextTackle[id] = ticks + 66;
          if (engine.resolveTackle(id, carrier) == Tackle.won &&
              p.position.x * dir > 0) {
            engine.stats[team]!.highRecoveries++;
          }
          if (engine.state.phase != Phase.inPlay) return;
        }
      }
    }
    if (carrier != null &&
        engine.controller == carrier &&
        ticks >= _nextChoice) {
      _choose(carrier);
    }
  }

  void _choose(String id) {
    final team = engine._team[id]!,
        dir = engine.state.attackDirection(team),
        p = engine.active[id]!.position,
        t = engine.tactics[team]!;
    final opponents = engine.active.entries
        .where((e) => engine._team[e.key] != team)
        .toList();
    double space(Vec2 point) => opponents.fold(
      100.0,
      (v, e) => math.min(v, (e.value.position - point).length),
    );
    final pressure = space(p), distance = Pitch.halfX - dir * p.x;
    final keeper = opponents.firstWhere(
      (e) => engine._roster[e.key]!.position.toLowerCase() == 'gk',
      orElse: () => opponents.first,
    );
    final goal = Vec2(
      dir * Pitch.halfX,
      (keeper.value.position.y > 0 ? -1 : 1) * (1.75 + rng.nextDouble() * 1.4),
    );
    var score = 4.0 + math.min(pressure, 10) * .65;
    String? receiver;
    Vec2? aim;
    var shooting = false;
    for (final e in engine.active.entries) {
      if (e.key == id || engine._team[e.key] != team) continue;
      final dest = e.value.position + e.value.velocity * .35,
          gap = dest - p,
          len = gap.length;
      if (len < 3 || len > 45) continue;
      var lane = 10.0;
      for (final opp in opponents) {
        final v = opp.value.position - p,
            along = (v.x * gap.x + v.y * gap.y) / (len * len);
        if (along > .04 && along < .94) {
          lane = math.min(lane, (v - gap * along).length);
        }
      }
      final value =
          (t['shout'] == 'hold' ? 4 : 0) +
          gap.x * dir * .65 +
          math.min(space(dest), 10) * .55 +
          lane * .45 -
          len *
              (t['passing'] == 'long'
                  ? 0.07
                  : t['passing'] == 'short'
                  ? 0.48
                  : .29) +
          rng.nextDouble() * 3 +
          (pressure < 4 ? 4 : 0);
      if (value > score) {
        score = value;
        aim = dest;
        receiver = e.key;
      }
    }
    final shotScore =
        37 - distance * .65 - p.y.abs() * .25 + rng.nextDouble() * 4;
    if (distance < 33 && shotScore > score) {
      aim = goal;
      shooting = true;
      receiver = null;
    }
    if (shooting && distance > 20 && rng.chance(.36)) {
      aim = null;
      shooting = false;
    }
    if (aim == null && distance > 75 && pressure < 3) {
      aim = Vec2(dir * 24, -p.y * .5);
    }
    _nextChoice =
        ticks +
        (t['tempo'] == 'fast'
            ? 18
            : t['tempo'] == 'slow'
            ? 42
            : 30);
    if (aim == null) return;
    final skill = rating(id, shooting ? 'shooting' : 'passing');
    final error =
        (105 - skill) * (shooting ? .00048 : .0013) * (pressure < 4 ? 1.6 : 1);
    final v = aim - engine.physics.ball.position,
        angle = rng.normal(
          0,
          error.abs() *
              (1.4 - rating(id, 'composure').clamp(1, 99) / 120) *
              (t['tempo'] == 'fast' ? 1.15 : 1),
        );
    final direction = Vec2(
      v.x * math.cos(angle) - v.y * math.sin(angle),
      v.y * math.cos(angle) + v.x * math.sin(angle),
    );
    final speed = shooting
        ? EngineConfig.maxShot * (.93 + .07 * skill.clamp(1, 99) / 99)
        : ((v.length * .7 + 15) * (t['tempo'] == 'fast' ? 1.1 : 1)).clamp(
            14.0,
            30.0,
          );
    if (engine.kick(id, direction, speed, shot: shooting, receiver: receiver)) {
      _kicker = id;
      _lastKick = ticks;
      if (!shooting) {
        engine.stats[team]!.passDistance += v.length;
      }
    }
  }
}
