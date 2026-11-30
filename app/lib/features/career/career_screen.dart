import 'dart:convert';
import 'package:flutter/material.dart' hide Focus;
import 'package:flutter/services.dart';
import 'package:game_core/game_core.dart';
import 'package:match_engine/match_engine.dart' hide Card;
import '../../infrastructure/data_pack_loader.dart';
import '../../infrastructure/save_store.dart';
import '../../l10n/app_localizations.dart';
import '../../match_view/match_screen.dart';
import 'career_setup.dart';
import 'standings_screen.dart';

class CareerScreen extends StatefulWidget {
  const CareerScreen({super.key, this.store, this.quick = false});
  final SaveStore? store;
  final bool quick;
  @override
  State<CareerScreen> createState() => _CareerState();
}

class _CareerState extends State<CareerScreen> with WidgetsBindingObserver {
  late final SaveStore store = widget.store ?? SaveStore.platform();
  World? world, preview;
  DataPack? data;
  int tab = 0, slot = 1, sort = 0;
  PlayerId? swap;
  String? error;
  bool busy = true;
  Future<void> writes = Future.value();
  AppLocalizations get s => AppLocalizations.of(context)!;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  Future<void> _init() async {
    try {
      if (!widget.quick) {
        try {
          final bytes = await store.read(0);
          if (bytes != null) {
            final saved = SaveCodec.decode(bytes).world;
            if (mounted) {
              setState(() {
                world = saved;
                busy = false;
              });
            }
            return;
          }
        } catch (_) {
          if (mounted) error = s.loadFailed;
        }
      }
      data = await loadDefaultDataPack();
      preview = WorldGenerator(1, data!).generate();
      if (widget.quick) {
        if (!mounted) return;
        await _watch(preview!.clubs[0], preview!.clubs[1], 1, Team.home);
        if (mounted) Navigator.pop(context);
        return;
      }
    } catch (_) {
      if (mounted) error = s.loadFailed;
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // An active commit already owns the newest snapshot in the write queue.
    if (state == AppLifecycleState.paused && world != null && !busy) {
      _save(world!, 0).catchError((Object e) {
        if (mounted) setState(() => error = s.storageError);
      });
    }
  }

  Future<void> _save(World w, int slot) {
    final op = writes.then(
      (_) => store.write(slot, SaveCodec.encode(w, label: w.managed.name)),
    );
    writes = op.catchError((Object _) {});
    return op;
  }

  Future<void> _commit(World w) async {
    await _save(w, 0);
    if (mounted) setState(() => world = w);
  }

  Future<void> _run(Future<void> Function() action) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action();
    } on StateError {
      if (mounted) setState(() => error = s.invalidLineup);
    } catch (_) {
      if (mounted) setState(() => error = s.storageError);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  /// Shows the match and returns its report, or null when the manager left
  /// before the final whistle (the match then stays unplayed).
  Future<MatchReport?> _watch(Club home, Club away, int seed, Team user) async {
    final source = LiveEngineSource(
      FullEngineSimulator().create(home, away, seed),
    );
    final result = await Navigator.push<({int home, int away})>(
      context,
      MaterialPageRoute(
        builder: (_) => MatchScreen(
          source: source,
          home: home.shortName,
          away: away.shortName,
          team: user,
          speed: world?.office['speed'] as int? ?? 1,
        ),
      ),
    );
    if (result == null || !source.finished) return null;
    return reportFromEngine(
      source.match.engine,
      source.events.map((e) => e.event),
    );
  }

  Future<void> _advance() async {
    var w = world!, f = w.nextMatch;
    if (f == null) return;
    if (w.date != f.date) {
      while (w.date.daysSinceEpoch < f.date.daysSinceEpoch && !w.dismissed) {
        w = w.advanceDay();
        await _commit(w);
        if (!mounted) return;
      }
      return;
    }
    final h = w.clubs.firstWhere((c) => c.id == f.home),
        a = w.clubs.firstWhere((c) => c.id == f.away);
    if (!validLineup(w.managed)) {
      setState(() => error = s.invalidLineup);
      return;
    }
    final report = await _watch(
      w.fielded(h),
      w.fielded(a),
      w.seedFor(f),
      h.id == w.manager.club ? Team.home : Team.away,
    );
    if (report != null) await _commit(w.advanceDay(userReport: report));
  }

  Widget button(String label, Future<void> Function() action) => TextButton(
    onPressed: busy ? null : () => _run(action),
    child: Text(label),
  );
  Widget section(String title, List<Widget> contents) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...contents,
        ],
      ),
    ),
  );
  Widget choice<T>(
    String label,
    T current,
    Map<T, String> choices,
    void Function(T) change,
  ) => DropdownButtonFormField<T>(
    key: ValueKey((label, current)),
    decoration: InputDecoration(labelText: label),
    initialValue: current,
    isExpanded: true,
    items: [
      for (final e in choices.entries)
        DropdownMenuItem(
          value: e.key,
          child: Text(e.value, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: busy
        ? null
        : (v) {
            if (v != null) change(v);
          },
  );
  String date(GameDate d) =>
      MaterialLocalizations.of(context).formatCompactDate(d.calendarDate);
  Widget home(World w) {
    final f = w.nextMatch, club = w.managed, table = w.table(w.division);
    final reports = w.matchReports;
    final unread = reports.where((f) => !f.reportRead).length;
    return Column(
      children: [
        section(club.name, [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: ManagerPortrait(index: w.manager.avatar),
            title: Text(w.manager.name),
            subtitle: Text(date(w.date)),
          ),
          if (f != null) ...[
            Text(s.nextMatch),
            Text(
              '${w.clubs.firstWhere((c) => c.id == (f.home == club.id ? f.away : f.home)).name} · ${date(f.date)} · ${f.home == club.id ? s.homeSide : s.awaySide}',
            ),
            FilledButton(
              onPressed: busy ? null : () => _run(_advance),
              child: Text(w.date == f.date ? s.playMatch : s.matchDay),
            ),
          ] else ...[
            Text(s.seasonOver),
            if (w.seasonFinished) ...seasonSummary(w),
          ],
        ]),
        section(s.standings, [
          for (final (i, r) in table.indexed)
            if (i < 3 || r.club == club.id)
              Text(
                '${i + 1}. ${w.clubs.firstWhere((c) => c.id == r.club).name} · ${r.points} ${s.points}',
              ),
          TextButton(
            onPressed: busy
                ? null
                : () => Navigator.push<void>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => StandingsScreen(world: w),
                    ),
                  ),
            child: Text(s.fullStandings),
          ),
        ]),
        section(s.squad, [
          Text(
            '${s.condition} %${(club.squad.fold(0, (v, p) => v + p.fitness) / club.squad.length).round()} · ${s.morale} %${(club.squad.fold(0, (v, p) => v + p.morale) / club.squad.length).round()}',
          ),
          Text(
            '${s.injured} ${club.squad.where((p) => p.injuryDays > 0).length} · ${s.suspended} ${club.squad.where((p) => p.suspensionMatches > 0).length}',
          ),
        ]),
        section(s.inbox, [
          if (w.pressAvailable)
            button(s.pressRoom, () => press(w))
          else
            Text(s.alreadyAnswered),
          if (!w.office.containsKey('sponsor'))
            ExpansionTile(
              title: Text(s.sponsor),
              subtitle: Text(s.offerDeadline(date(w.sponsorDeadline))),
              children: sponsorChoices(w),
            )
          else
            ListTile(
              leading: const Icon(Icons.handshake_outlined),
              title: Text(s.sponsor),
              subtitle: Text(
                w.office['sponsorByAssistant'] == true
                    ? s.assistantSponsor
                    : sponsorLabels[w.office['sponsor'] as int],
              ),
            ),
          ExpansionTile(
            title: Text(s.seasonMatchReports),
            subtitle: Text(s.unreadReports(unread)),
            children: [
              if (reports.isEmpty) ListTile(title: Text(s.firstReportHint)),
              for (final f in reports)
                ListTile(
                  leading: Icon(
                    f.reportRead ? Icons.drafts_outlined : Icons.mail_outline,
                  ),
                  title: Text(
                    '${w.clubs.firstWhere((c) => c.id == f.home).name} ${f.result!.homeGoals}–${f.result!.awayGoals} ${w.clubs.firstWhere((c) => c.id == f.away).name}',
                  ),
                  subtitle: Text(date(f.date)),
                  trailing: f.reportRead
                      ? null
                      : IconButton(
                          tooltip: s.markReportRead,
                          onPressed: busy
                              ? null
                              : () => _run(() => _commit(w.markReportRead(f))),
                          icon: const Icon(Icons.done),
                        ),
                ),
            ],
          ),
        ]),
        section(s.saveGame, [
          choice(s.slot, slot, {
            for (var i = 1; i <= 3; i++) i: '$i',
          }, (v) => setState(() => slot = v)),
          Wrap(
            children: [
              button(s.saveGame, () => _save(w, slot)),
              button(s.loadGame, () async {
                final b = await store.read(slot);
                if (b == null) {
                  setState(() => error = s.emptySlot);
                  return;
                }
                await _commit(SaveCodec.decode(b).world);
              }),
            ],
          ),
          choice(
            s.matchSpeed,
            w.office['speed'] as int? ?? 1,
            {1: '1×', 2: '2×', 4: '4×'},
            (v) => _run(
              () => _commit(w.copyWith(office: {...w.office, 'speed': v})),
            ),
          ),
        ]),
      ],
    );
  }

  List<Widget> awardRows(LeagueLeaders? scorers, LeagueLeaders? assisters) => [
    for (final (label, award) in [
      (s.topScorers, scorers),
      (s.topAssisters, assisters),
    ])
      if (award != null)
        Text('$label · ${award.total} · ${award.names.join(', ')}'),
  ];

  List<Widget> seasonSummary(World w) {
    final outcome = w.outcomeOf(w.division), champion = outcome.champion;
    String names(Iterable<ClubId> ids) =>
        ids.map((id) => w.clubs.firstWhere((c) => c.id == id).name).join(', ');
    return [
      Text(
        '${s.finalRank} ${outcome.rankOf(w.manager.club)} · ${s.targetRankLabel} ${w.targetRank}',
      ),
      if (champion != null) Text('${s.champion}: ${names([champion])}'),
      ...awardRows(
        w.leagueLeaders(w.division, (p) => p.seasonGoals),
        w.leagueLeaders(w.division, (p) => p.seasonAssists),
      ),
      if (outcome.promoted.isNotEmpty)
        Text('${s.promotedClubs}: ${names(outcome.promoted)}'),
      if (outcome.relegated.isNotEmpty)
        Text('${s.relegatedClubs}: ${names(outcome.relegated)}'),
      FilledButton(
        onPressed: busy ? null : () => _run(() => _commit(w.startNextSeason())),
        child: Text(s.nextSeason),
      ),
    ];
  }

  Future<void> press(World w) async {
    final lang = Localizations.localeOf(context).languageCode;
    final questions =
        (jsonDecode(
                  await rootBundle.loadString(
                    'assets/content/press_$lang.json',
                  ),
                )
                as List<Object?>)
            .cast<Json>();
    final rank =
        w.table(w.division).indexWhere((r) => r.club == w.manager.club) + 1;
    final trigger = w.managed.boardTrust < 35
        ? 'board'
        : w.managed.squad.any((p) => p.morale < 40)
        ? 'squad'
        : rank < 4
        ? 'top'
        : rank > 14
        ? 'survival'
        : 'post';
    final matching = questions.where((q) => q['context'] == trigger).toList();
    final pool = matching.isEmpty ? questions : matching;
    if (pool.isEmpty) return;
    final q = pool[w.date.daysSinceEpoch % pool.length];
    if (!mounted) return;
    final v = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(q['question'] as String),
        children: [
          for (final a in (q['answers'] as List<Object?>).cast<Json>())
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, a['tone']),
              child: Text(a['text'] as String),
            ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 3),
            child: Text(s.assistant),
          ),
        ],
      ),
    );
    if (v != null) await _commit(w.answerPress(v));
  }

  Future<void> detail(Player p) async => showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(p.name),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${p.position.name.toUpperCase()} · ${s.playerWage} €${p.contract.wage.amount} · ${date(p.contract.end)}',
            ),
            Text(s.seasonContributions(p.seasonGoals, p.seasonAssists)),
            for (final (i, a) in Attribute.values.indexed)
              ListTile(
                dense: true,
                title: Text(s.attributeNames.split(',')[i]),
                trailing: Text('${p.attributes.value(a)}'),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.back)),
      ],
    ),
  );
  Widget squad(World w) {
    final list = [...w.managed.squad];
    int value(Player p) => switch (sort) {
      1 => -p.attributes.overall(p.position),
      2 => -p.birthDate.daysSinceEpoch,
      3 => -p.fitness,
      4 => -p.morale,
      5 => -p.marketValue.amount,
      _ => p.position.index,
    };
    list.sort((a, b) => value(a).compareTo(value(b)));
    return section(s.squad, [
      choice(s.sortBy, sort, {
        for (final (i, v) in [
          s.position,
          s.rating,
          s.playerAge,
          s.condition,
          s.morale,
          s.marketValue,
        ].indexed)
          i: v,
      }, (v) => setState(() => sort = v)),
      for (final p in list)
        ListTile(
          title: Text(p.name),
          subtitle: Text(
            [
              p.position.name.toUpperCase(),
              '${s.condition} %${p.fitness}',
              if (p.injuryDays > 0)
                '${s.injured} ${p.injuryDays} ${s.daysUnit}',
              if (p.suspensionMatches > 0)
                '${s.suspended} ${p.suspensionMatches} ${s.matchesUnit}',
              if (p.yellowCards > 0) '${s.yellowCards} ${p.yellowCards}',
            ].join(' · '),
          ),
          trailing: Text('${p.attributes.overall(p.position)}'),
          leading: p.injuryDays > 0
              ? const Icon(Icons.medical_services)
              : p.suspensionMatches > 0
              ? const Icon(Icons.block)
              : null,
          onTap: () => detail(p),
        ),
    ]);
  }

  Widget tactics(World w) {
    final c = w.managed, t = c.tactic ?? defaultTactic(c), line = c.lineup!;
    final settings = [
      t.mentality.name,
      t.press.name,
      t.tempo.name,
      t.width.name,
      t.passing.name,
      t.backLine.name,
    ];
    return section(s.tactic, [
      Text('${s.lineupFit} %${c.tacticalFamiliarity}'),
      Text(s.tacticHint),
      choice(
        s.formationLabel,
        t.formation,
        {
          for (final f in Formation.values)
            f: f.name.substring(1).split('').join('-'),
        },
        (v) => _run(() => _commit(w.changeTactic(t.copyWith(formation: v)))),
      ),
      for (final (i, k) in tacticKeys.indexed)
        choice(
          s.settingsTitles.split(',')[i],
          settings[i],
          {
            for (final (j, v) in tacticValues[i].indexed)
              v: tacticLabels(s)[i][j],
          },
          (v) => _run(
            () =>
                _commit(w.changeTactic(Tactic.fromJson({...t.toJson(), k: v}))),
          ),
        ),
      button(s.autoLineup, () => _commit(w.autoLineup())),
      Text(s.slotSwap),
      for (final (i, id) in [...line.starters, ...line.bench].indexed)
        ListTile(
          selected: swap == id,
          title: Text(c.squad.firstWhere((p) => p.id == id).name),
          leading: Text(i < 11 ? 'XI' : '↔'),
          trailing: Text(
            i < 11 ? formationSlots(t.formation)[i].name.toUpperCase() : '',
          ),
          onTap: busy
              ? null
              : () => _run(() async {
                  if (swap == null) {
                    setState(() => swap = id);
                    return;
                  }
                  final all = [...line.starters, ...line.bench],
                      j = all.indexOf(swap!);
                  all[j] = id;
                  all[i] = swap!;
                  swap = null;
                  await _commit(
                    w.updateClub(
                      c.copyWith(
                        lineup: () => Lineup(
                          starters: all.take(11).toList(),
                          bench: all.skip(11).toList(),
                        ),
                      ),
                    ),
                  );
                }),
        ),
      for (var i = 1; i <= 3; i++)
        Wrap(
          children: [
            button(
              '${s.saveGame} · ${s.preset} $i',
              () => _commit(w.savePreset('$i')),
            ),
            if ((w.office['presets'] as Json? ?? {}).containsKey('$i'))
              button(
                '${s.loadGame} $i',
                () => _commit(
                  w.changeTactic(
                    Tactic.fromJson(
                      (w.office['presets'] as Json)['$i'] as Json,
                    ),
                  ),
                ),
              ),
          ],
        ),
    ]);
  }

  Widget training(World w) {
    final c = w.managed,
        p =
            c.trainingPlan ??
            TrainingPlan(
              focus: Focus.fitness,
              intensity: Intensity.normal,
              individuals: [],
            );
    Future<void> apply(TrainingPlan? v) =>
        _commit(w.updateClub(c.copyWith(trainingPlan: () => v)));
    return section(s.training, [
      SwitchListTile(
        title: Text(s.assistant),
        value: c.trainingPlan == null,
        onChanged: busy ? null : (v) => _run(() => apply(v ? null : p)),
      ),
      Text(s.intensityHint),
      choice(s.trainingFocus, p.focus, {
        for (final f in Focus.values) f: s.focusOptions.split(',')[f.index],
      }, (v) => _run(() => apply(p.copyWith(focus: v)))),
      choice(s.intensity, p.intensity, {
        for (final f in Intensity.values) f: s.loadOptions.split(',')[f.index],
      }, (v) => _run(() => apply(p.copyWith(intensity: v)))),
    ]);
  }

  List<String> get sponsorLabels => [s.fixedDeal, s.bonusDeal, s.shortDeal];
  List<Widget> sponsorChoices(World w) => [
    Text(s.offerDefault),
    for (final (i, v) in sponsorLabels.indexed)
      button(v, () => _commit(w.selectSponsor(i))),
  ];

  Widget finance(World w) {
    final c = w.managed;
    return section(s.financials, [
      Text('${s.budget} €${c.budget.amount}'),
      Text(
        '${s.trust} ${c.boardTrust} · ${s.fans} ${c.fanSupport} · ${s.targetRankLabel} ${w.targetRank}',
      ),
      choice(s.price, w.ticketLevel, {
        for (final (i, v) in s.priceOptions.split(',').indexed) i: v,
      }, (v) => _run(() => _commit(w.setTicket(v)))),
      if (!w.office.containsKey('sponsor')) ...[
        Text(s.sponsor),
        Text(s.offerDeadline(date(w.sponsorDeadline))),
        ...sponsorChoices(w),
      ],
      for (final row
          in (w.office['weeks'] as List<Object?>? ?? []).cast<Json>())
        ListTile(
          title: Text('${s.income} €${row["income"]}'),
          subtitle: Text('${s.payroll} €${row["wages"]}'),
        ),
      if (w.history.isNotEmpty) Text(s.seasonHistory),
      for (final r in w.history.reversed)
        ListTile(
          dense: true,
          title: Text(
            '${r.startYear}–${r.startYear + 1} · ${w.competitions.firstWhere((c) => c.id == r.competition).name}',
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (r.promoted) Text(s.promotedLabel),
              if (r.relegated) Text(s.relegatedLabel),
              ...awardRows(r.scorers, r.assisters),
            ],
          ),
          trailing: Text('${r.rank}. · ${r.points} ${s.points}'),
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final w = world, labels = [s.home, s.squad, s.tactic, s.training, s.club];
    const icons = [
      Icons.home,
      Icons.groups,
      Icons.dashboard,
      Icons.directions_run,
      Icons.shield,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(w == null ? s.career : labels[tab])),
      bottomNavigationBar: w == null
          ? null
          : NavigationBar(
              selectedIndex: tab,
              onDestinationSelected: (v) => setState(() => tab = v),
              destinations: [
                for (final (i, v) in labels.indexed)
                  NavigationDestination(icon: Icon(icons[i]), label: v),
              ],
            ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            if (busy) const LinearProgressIndicator(),
            if (error != null) Text(error!),
            if (w == null)
              if (preview != null && data != null)
                CareerSetup(
                  initial: preview!,
                  data: data!,
                  busy: busy,
                  onStart: (career) => _run(() => _commit(career)),
                )
              else
                const SizedBox()
            else if (w.dismissed)
              section(s.dismissal, [
                for (final c
                    in w.clubs.where((c) => c.id != w.manager.club).take(3))
                  button(
                    c.name,
                    () => _commit(
                      w.copyWith(
                        manager: w.manager.copyWith(club: c.id),
                        office: {},
                      ),
                    ),
                  ),
              ])
            else
              switch (tab) {
                0 => home(w),
                1 => squad(w),
                2 => tactics(w),
                3 => training(w),
                _ => finance(w),
              },
          ],
        ),
      ),
    );
  }
}
