import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:match_engine/match_engine.dart';
import '../l10n/app_localizations.dart';

class MatchScreen extends StatefulWidget {
  const MatchScreen({
    super.key,
    required this.source,
    required this.home,
    required this.away,
    this.team = Team.home,
    this.speed = 1,
  });
  final MatchFrameSource source;
  final String home, away;
  final Team team;
  final int speed;
  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker ticker = createTicker(_tick)..start();
  late int speed = widget.speed;
  bool paused = false, skipping = false, talked = false;
  int tab = 0;
  Duration? previous;
  double accumulated = 0;
  LiveEngineSource? get live => widget.source is LiveEngineSource
      ? widget.source as LiveEngineSource
      : null;
  @override
  void initState() {
    super.initState();
    ticker;
  }

  void _tick(Duration now) {
    final dt = previous == null
        ? 0.0
        : (now - previous!).inMicroseconds / 1000000;
    previous = now;
    if (paused || skipping || widget.source.finished) return;
    accumulated += math.min(dt, .1) * 60 * speed;
    while (accumulated >= 1 && !widget.source.finished) {
      widget.source.step();
      accumulated--;
      if (live?.match.engine.state.phase == Phase.halfTime && !talked) {
        paused = true;
        talked = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _talk();
        });
        break;
      }
    }
    setState(() {});
  }

  Future<void> _talk() async {
    final s = AppLocalizations.of(context)!;
    final choice = await showModalBottomSheet<int>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(s.halfTimeTalk),
            for (final (i, label) in [
              s.keepCalm,
              s.inspire,
              s.challenge,
              s.teamTalkSkip,
            ].indexed)
              ListTile(title: Text(label), onTap: () => Navigator.pop(ctx, i)),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (choice != null && choice < 3) {
      final f = widget.source.frame;
      final diff = (f.home - f.away) * (widget.team == Team.home ? 1 : -1);
      widget.source.command(
        ApplyMoraleDelta(
          widget.team,
          [diff >= 0 ? 3 : 1, 3, diff < 0 ? 4 : -3][choice],
        ),
      );
    }
    setState(() => paused = false);
  }

  Future<void> skip() async {
    if (skipping) return;
    setState(() => skipping = true);
    while (mounted && !widget.source.finished) {
      for (var i = 0; i < 240 && !widget.source.finished; i++) {
        widget.source.step();
      }
      await Future<void>.delayed(Duration.zero);
    }
    if (mounted) setState(() => skipping = false);
  }

  Future<void> commands() async {
    final match = live?.match;
    if (match == null) return;
    final engine = match.engine,
        s = AppLocalizations.of(context)!,
        sheet = widget.team == Team.home
            ? engine.setup.home
            : engine.setup.away;
    final first = [
          ...sheet.starters,
          ...sheet.bench,
        ].where((p) => engine.active.containsKey(p.id)).toList(),
        bench = sheet.bench
            .where((p) => !engine.active.containsKey(p.id))
            .toList();
    var out = first.firstOrNull?.id, input = bench.firstOrNull?.id;
    setState(() => paused = true);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (out != null && input != null)
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButton<String>(
                          value: out,
                          items: [
                            for (final p in first)
                              DropdownMenuItem(
                                value: p.id,
                                child: Text(
                                  '#${p.number} · ${match.fitness[p.id]!.round()}%',
                                ),
                              ),
                          ],
                          onChanged: (v) => refresh(() => out = v),
                        ),
                      ),
                      Expanded(
                        child: DropdownButton<String>(
                          value: input,
                          items: [
                            for (final p in bench)
                              DropdownMenuItem(
                                value: p.id,
                                child: Text('#${p.number}'),
                              ),
                          ],
                          onChanged: (v) => refresh(() => input = v),
                        ),
                      ),
                    ],
                  ),
                if (out != null && input != null)
                  TextButton(
                    onPressed: () {
                      if (widget.source.command(
                        Substitution(widget.team, out!, input!),
                      )) {
                        Navigator.pop(ctx);
                      }
                    },
                    child: Text(s.substitute),
                  ),
                for (final (i, key) in tacticKeys.indexed)
                  DropdownButtonFormField<String>(
                    initialValue:
                        engine.tactics[widget.team]![key] ??
                        tacticValues[i][tacticValues[i].length ~/ 2],
                    decoration: InputDecoration(
                      labelText: s.settingsTitles.split(',')[i],
                    ),
                    items: [
                      for (final (j, v) in tacticValues[i].indexed)
                        DropdownMenuItem(
                          value: v,
                          child: Text(tacticLabels(s)[i][j]),
                        ),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        widget.source.command(
                          ChangeTactic(widget.team, {
                            ...engine.tactics[widget.team]!,
                            key: v,
                          }),
                        );
                      }
                    },
                  ),
                Wrap(
                  children: [
                    for (final (i, title) in [
                      s.pressShout,
                      s.holdShout,
                      s.wideShout,
                      s.retreatShout,
                    ].indexed)
                      TextButton(
                        onPressed: () {
                          widget.source.command(
                            QuickShout(widget.team, Shout.values[i]),
                          );
                          Navigator.pop(ctx);
                        },
                        child: Text(title),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (mounted) setState(() => paused = false);
  }

  @override
  void dispose() {
    ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!,
        f = widget.source.frame,
        engine = live?.match.engine;
    final ids = engine == null
        ? (widget.source is ReplaySource
              ? ((widget.source as ReplaySource).replay.header['home']
                        as List<Object?>)
                    .cast<Map<String, Object?>>()
                    .map((p) => p['id'] as String)
                    .toSet()
              : <String>{})
        : [
            ...engine.setup.home.starters,
            ...engine.setup.home.bench,
          ].map((p) => p.id).toSet();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.home}  ${f.home} – ${f.away}  ${widget.away}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Text("${f.minute}′"),
            Wrap(
              children: [
                for (final (i, t) in [
                  s.pitchTab,
                  s.statsTab,
                  s.playersTab,
                ].indexed)
                  TextButton(
                    onPressed: () => setState(() => tab = i),
                    child: Text(t),
                  ),
              ],
            ),
            Expanded(
              child: tab == 0
                  ? CustomPaint(size: Size.infinite, painter: _Pitch(f, ids))
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (engine != null && tab == 1)
                          for (final (label, h, a) in [
                            (
                              s.shots,
                              engine.stats[Team.home]!.shots,
                              engine.stats[Team.away]!.shots,
                            ),
                            (
                              s.passes,
                              engine.stats[Team.home]!.passes,
                              engine.stats[Team.away]!.passes,
                            ),
                            (
                              s.recoveries,
                              engine.stats[Team.home]!.recoveries,
                              engine.stats[Team.away]!.recoveries,
                            ),
                          ])
                            ListTile(
                              title: Text(label),
                              trailing: Text('$h — $a'),
                            ),
                        if (tab == 2)
                          for (final id in f.positions.keys.where(
                            (id) => id.isNotEmpty,
                          ))
                            ListTile(
                              title: Text(id),
                              trailing: Text(
                                live == null
                                    ? ''
                                    : '${live!.match.playerRating(id).toStringAsFixed(1)} · ${live!.match.fitness[id]!.round()}%',
                              ),
                            ),
                      ],
                    ),
            ),
            if (live?.events.isNotEmpty == true)
              Text(
                "${live!.events.last.event.minute}′ · ${s.eventNames.split(',')[eventKeys.indexOf(eventType(live!.events.last.event))]}",
              ),
            if (widget.source.finished)
              FilledButton(
                onPressed: () =>
                    Navigator.pop(context, (home: f.home, away: f.away)),
                child: Text(s.continueCareer),
              )
            else
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(paused ? Icons.play_arrow : Icons.pause),
                    onPressed: () => setState(() => paused = !paused),
                  ),
                  TextButton(
                    onPressed: () =>
                        setState(() => speed = speed == 4 ? 1 : speed * 2),
                    child: Text('$speed×'),
                  ),
                  if (live != null)
                    IconButton(
                      icon: const Icon(Icons.tune),
                      tooltip: s.tactic,
                      onPressed: commands,
                    ),
                  TextButton(
                    onPressed: skipping ? null : skip,
                    child: Text(s.skipMatch),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

const eventKeys = [
  'goal',
  'corner',
  'substitution',
  'kickoff',
  'onTarget',
  'offTarget',
  'save',
  'foul',
  'yellow',
  'red',
  'offside',
  'injury',
  'penalty',
  'missedPenalty',
  'halfTime',
  'fullTime',
];
const tacticKeys = [
  'mentality',
  'press',
  'tempo',
  'width',
  'passing',
  'backLine',
];
const tacticValues = [
  ['veryDefensive', 'defensive', 'balanced', 'attacking', 'veryAttacking'],
  ['low', 'medium', 'high'],
  ['slow', 'normal', 'fast'],
  ['narrow', 'normal', 'wide'],
  ['short', 'mixed', 'long'],
  ['deep', 'normal', 'high'],
];
List<List<String>> tacticLabels(AppLocalizations s) => [
  s.mentalityOptions,
  s.pressOptions,
  s.tempoOptions,
  s.widthOptions,
  s.passingOptions,
  s.lineOptions,
].map((v) => v.split(',')).toList();

class _Pitch extends CustomPainter {
  _Pitch(this.frame, this.home);
  final MatchFrame frame;
  final Set<String> home;
  @override
  void paint(Canvas canvas, Size size) {
    final vertical = size.height > size.width;
    final scale = math.min(
      size.width / (vertical ? 74 : 111),
      size.height / (vertical ? 111 : 74),
    );
    canvas.translate(size.width / 2, size.height / 2);
    if (vertical) canvas.rotate(-math.pi / 2);
    canvas.scale(scale);
    final rect = Rect.fromCenter(center: Offset.zero, width: 105, height: 68);
    canvas.drawRect(rect, Paint()..color = const Color(0xff435c74));
    final line = Paint()
      ..color = const Color(0xffece9dc)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .35;
    canvas.drawRect(rect, line);
    canvas.drawLine(const Offset(0, -34), const Offset(0, 34), line);
    canvas.drawCircle(Offset.zero, 9.15, line);
    for (final sign in [-1, 1]) {
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(sign * 44.25, 0),
          width: 16.5,
          height: 40.32,
        ),
        line,
      );
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(sign * 49.75, 0),
          width: 5.5,
          height: 18.32,
        ),
        line,
      );
    }
    for (final e in frame.positions.entries) {
      final p = Offset(e.value.x, e.value.y);
      canvas.drawCircle(
        p,
        e.key.isEmpty ? 0.85 : 1.35,
        Paint()
          ..color = e.key.isEmpty
              ? Colors.white
              : home.contains(e.key)
              ? const Color(0xffffd99b)
              : const Color(0xffff7466),
      );
      if (e.key == frame.owner) canvas.drawCircle(p, 2, line);
    }
  }

  @override
  bool shouldRepaint(_Pitch old) => old.frame.tick != frame.tick;
}
