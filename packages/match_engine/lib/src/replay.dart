import 'dart:convert';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'match.dart';
import 'physics.dart';

class MatchFrame {
  const MatchFrame(
    this.tick,
    this.minute,
    this.home,
    this.away,
    this.owner,
    this.positions,
  );
  final int tick, minute, home, away;
  final String? owner;
  final Map<String, Vec2> positions;
  static MatchFrame interpolate(MatchFrame a, MatchFrame b, int tick) {
    final ratio = b.tick == a.tick
        ? 0.0
        : ((tick - a.tick) / (b.tick - a.tick)).clamp(0.0, 1.0);
    return MatchFrame(tick, a.minute, a.home, a.away, a.owner, {
      for (final e in a.positions.entries)
        e.key: e.value + ((b.positions[e.key] ?? e.value) - e.value) * ratio,
    });
  }
}

abstract interface class MatchFrameSource {
  MatchFrame get frame;
  bool get finished;
  void step();
  bool command(MatchCommand c);
}

class LiveEngineSource implements MatchFrameSource {
  LiveEngineSource(this.match);
  final FootballMatch match;
  final events = <({int tick, MatchEvent event})>[];
  @override
  MatchFrame get frame {
    final e = match.engine, s = e.state;
    return MatchFrame(
      match.ticks,
      s.minute,
      s.homeGoals,
      s.awayGoals,
      e.controller,
      {
        for (final item in e.active.entries) item.key: item.value.position,
        '': e.physics.ball.position,
      },
    );
  }

  @override
  bool get finished => match.engine.isFinished;
  @override
  void step() {
    match.step();
    for (final event in match.engine.drainEvents()) {
      events.add((tick: match.ticks, event: event));
    }
  }

  @override
  bool command(MatchCommand c) => match.engine.applyCommand(c);
}

class MatchReplay {
  MatchReplay(this.header, this.frames, this.events);
  final Map<String, Object?> header;
  final List<MatchFrame> frames;
  final List<Map<String, Object?>> events;
  factory MatchReplay.record(LiveEngineSource source) {
    final setup = source.match.engine.setup;
    final frames = [source.frame];
    while (!source.finished) {
      source.step();
      if (source.match.ticks % 6 == 0 || source.finished) {
        frames.add(source.frame);
      }
    }
    return MatchReplay(
      {
        'version': engineVersion,
        'seed': setup.seed,
        for (final team in Team.values)
          team.name: [
            for (final p in [
              ...(team == Team.home ? setup.home : setup.away).starters,
              ...(team == Team.home ? setup.home : setup.away).bench,
            ])
              {'id': p.id, 'number': p.number, 'position': p.position},
          ],
      },
      frames,
      [
        for (final e in source.events)
          {
            'tick': e.tick,
            'minute': e.event.minute,
            'player': e.event.player,
            'type': eventType(e.event),
            if (e.event case Goal g) ...{
              'team': g.team.name,
              'assist': g.assist,
              'ownGoal': g.ownGoal,
            },
            if (e.event case SubstitutionMade s) 'out': s.outId,
          },
      ],
    );
  }
  Uint8List encode() {
    final ids = frames.expand((f) => f.positions.keys).toSet().toList();
    final metadata = utf8.encode(
      jsonEncode({'format': 1, 'header': header, 'events': events, 'ids': ids}),
    );
    final stride = 12 + ids.length * 4;
    final raw = Uint8List(4 + metadata.length + stride * frames.length);
    final data = ByteData.sublistView(raw);
    data.setUint32(0, metadata.length);
    raw.setRange(4, 4 + metadata.length, metadata);
    var at = 4 + metadata.length;
    for (final f in frames) {
      data.setUint32(at, f.tick);
      data.setUint16(at + 4, f.minute);
      data.setUint16(at + 6, f.home);
      data.setUint16(at + 8, f.away);
      data.setInt16(at + 10, ids.indexOf(f.owner ?? '!'));
      at += 12;
      for (final id in ids) {
        final pos = f.positions[id];
        data.setInt16(at, pos == null ? -32768 : (pos.x * 64).round());
        data.setInt16(at + 2, pos == null ? -32768 : (pos.y * 64).round());
        at += 4;
      }
    }
    return GZipEncoder().encodeBytes(raw);
  }

  factory MatchReplay.decode(List<int> bytes) {
    final raw = GZipDecoder().decodeBytes(bytes),
        data = ByteData.sublistView(raw);
    final start = 4 + data.getUint32(0);
    final meta =
        jsonDecode(utf8.decode(raw.sublist(4, start))) as Map<String, Object?>;
    if (meta['format'] != 1) {
      throw const FormatException('Unsupported replay format');
    }
    final ids = (meta['ids'] as List<Object?>).cast<String>();
    final frames = <MatchFrame>[];
    for (var at = start; at < raw.length;) {
      final tick = data.getUint32(at),
          minute = data.getUint16(at + 4),
          home = data.getUint16(at + 6),
          away = data.getUint16(at + 8),
          owner = data.getInt16(at + 10);
      at += 12;
      final positions = <String, Vec2>{};
      for (final id in ids) {
        final x = data.getInt16(at), y = data.getInt16(at + 2);
        at += 4;
        if (x != -32768) positions[id] = Vec2(x / 64, y / 64);
      }
      frames.add(
        MatchFrame(
          tick,
          minute,
          home,
          away,
          owner < 0 ? null : ids[owner],
          positions,
        ),
      );
    }
    if (frames.isEmpty) throw const FormatException('Empty replay');
    return MatchReplay(
      meta['header'] as Map<String, Object?>,
      frames,
      (meta['events'] as List<Object?>).cast<Map<String, Object?>>(),
    );
  }
}

String eventType(MatchEvent e) => switch (e) {
  Goal() => 'goal',
  Corner() => 'corner',
  SubstitutionMade() => 'substitution',
  KickOff() => 'kickoff',
  ShotOnTarget() => 'onTarget',
  ShotOffTarget() => 'offTarget',
  Save() => 'save',
  Foul() => 'foul',
  YellowCard() => 'yellow',
  RedCard() => 'red',
  Offside() => 'offside',
  Injury() => 'injury',
  PenaltyAwarded() => 'penalty',
  PenaltyMissed() => 'missedPenalty',
  HalfTime() => 'halfTime',
  FullTime() => 'fullTime',
};

class ReplaySource implements MatchFrameSource {
  ReplaySource(this.replay);
  final MatchReplay replay;
  int tick = 0, _index = 0;
  @override
  MatchFrame get frame => _index == replay.frames.length - 1
      ? replay.frames.last
      : MatchFrame.interpolate(
          replay.frames[_index],
          replay.frames[_index + 1],
          tick,
        );
  @override
  bool get finished => tick >= replay.frames.last.tick;
  @override
  void step() {
    if (finished) return;
    tick++;
    if (_index + 1 < replay.frames.length &&
        tick >= replay.frames[_index + 1].tick) {
      _index++;
    }
  }

  @override
  bool command(MatchCommand c) => false;
}
