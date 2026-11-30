part of 'career.dart';

const _nameAttempts = 64;
const _seasonOfficeKeys = {
  'sponsor',
  'sponsorByAssistant',
  'sponsorDeadline',
  'income',
  'lowTrustWeeks',
  'pressWeek',
  'pressCount',
  'pressDay',
  'pledge',
};

/// Final standing of one league once its season is over.
class LeagueOutcome {
  LeagueOutcome({
    required this.league,
    required List<LeagueTableRow> table,
    required List<ClubId> promoted,
    required List<ClubId> relegated,
  }) : table = List.unmodifiable(table),
       promoted = List.unmodifiable(promoted),
       relegated = List.unmodifiable(relegated);
  final Competition league;

  /// Sorted, champion first.
  final List<LeagueTableRow> table;
  final List<ClubId> promoted;
  final List<ClubId> relegated;
  ClubId? get champion => table.firstOrNull?.club;

  /// One-based position, or zero when the club did not play in this league.
  int rankOf(ClubId club) => table.indexWhere((r) => r.club == club) + 1;
}

String _freshName(Club club, Rng rng) {
  final taken = {for (final p in club.squad) p.name};
  final parts = [
    for (final p in club.squad) p.name.trim().split(RegExp(r'\s+')),
  ];
  for (var attempt = 0; attempt < _nameAttempts; attempt++) {
    final name = '${rng.pick(parts).first} ${rng.pick(parts).last}';
    if (!taken.contains(name)) return name;
  }
  return '${parts.first.first} ${parts.last.last} ${taken.length + 1}';
}

/// A generated academy player for [club]. The name recombines names already
/// in the squad, so it stays inside the active data pack's naming.
Player youthPlayer(Club club, Position position, GameDate date, Rng rng) {
  if (club.squad.isEmpty) {
    throw StateError('Empty squad for ${club.id.value}');
  }
  var serial =
      club.squad.fold<int>(
        0,
        (top, p) =>
            math.max(top, int.tryParse(p.id.value.split('-').last) ?? 0),
      ) +
      1;
  while (club.squad.any((p) => p.id.value == '${club.id.value}-$serial')) {
    serial++;
  }
  final base = club.reputation - BalanceConfig.youthRatingGap;
  const spread = BalanceConfig.youthAttributeSpread;
  final attributes = PlayerAttributes.fromJson({
    for (final a in Attribute.values)
      a.name: (base + rng.nextInt(2 * spread + 1) - spread).clamp(
        BalanceConfig.minAttribute,
        BalanceConfig.maxAttribute,
      ),
  });
  final rating = attributes.overall(position);
  return Player(
    id: PlayerId(value: '${club.id.value}-$serial'),
    name: _freshName(club, rng),
    birthDate: GameDate.calendar(
      date.calendarDate.year -
          BalanceConfig.youthMinAge -
          rng.nextInt(BalanceConfig.youthAgeSpread),
      1 + rng.nextInt(12),
      1 + rng.nextInt(28),
    ),
    nationality: club.squad.first.nationality,
    position: position,
    secondaryPositions: const [],
    attributes: attributes,
    personality: rng.pick(Personality.values),
    potential:
        (rating +
                BalanceConfig.youthPotentialBase +
                rng.nextInt(BalanceConfig.youthPotentialSpread))
            .clamp(BalanceConfig.minAttribute, BalanceConfig.maxAttribute),
    consistency:
        BalanceConfig.consistencyFloor +
        rng.nextInt(BalanceConfig.consistencySpread),
    injuryProneness: rng.nextInt(BalanceConfig.injuryPronenessSpread),
    fitness: 100,
    morale: BalanceConfig.newPlayerMorale,
    form: const [],
    injuryDays: 0,
    suspensionMatches: 0,
    marketValue: Money(amount: BalanceConfig.valueFor(rating)),
    contract: Contract(
      wage: Money(amount: BalanceConfig.wageFor(rating)),
      end: GameDate.calendar(
        date.seasonYear + BalanceConfig.youthContractYears,
        6,
        30,
      ),
      role: Role.prospect,
    ),
  );
}

Position _thinnest(List<Player> eligible) {
  var best = Position.mc, deficit = -1000;
  for (final position in Position.values) {
    final wanted = position == Position.gk
        ? BalanceConfig.matchKeepers
        : WorldGenerator.positions.where((p) => p == position).length;
    final gap = wanted - eligible.where((p) => p.position == position).length;
    if (gap > deficit) {
      best = position;
      deficit = gap;
    }
  }
  return best;
}

/// Calls up academy players until [club] can name a full match sheet: eleven
/// starters and nine substitutes who are fit and not banned, one of them a
/// goalkeeper. Returns [club] itself when it already can.
Club ensureDepth(Club club, GameDate date, Rng rng) {
  var current = club;
  while (true) {
    final eligible = current.squad
        .where((p) => p.injuryDays == 0 && p.suspensionMatches == 0)
        .toList();
    final keeper = eligible.any((p) => p.position == Position.gk);
    if (keeper &&
        eligible.length >= BalanceConfig.starters + BalanceConfig.bench) {
      return current;
    }
    current = current.copyWith(
      squad: [
        ...current.squad,
        youthPlayer(
          current,
          keeper ? _thinnest(eligible) : Position.gk,
          date,
          rng,
        ),
      ],
    );
  }
}

Player _newSeasonPlayer(Player p, GameDate opening, int rest, Rng rng) {
  final rating = p.attributes.overall(p.position);
  final expired = p.contract.end.daysSinceEpoch < opening.daysSinceEpoch;
  return p.copyWith(
    fitness: 100,
    injuryDays: math.max(0, p.injuryDays - rest),
    suspensionMatches: 0,
    yellowCards: 0,
    seasonGoals: 0,
    seasonAssists: 0,
    marketValue: Money(amount: BalanceConfig.valueFor(rating)),
    contract: expired
        ? p.contract.copyWith(
            wage: Money(amount: BalanceConfig.wageFor(rating)),
            end: GameDate.calendar(
              opening.calendarDate.year +
                  1 +
                  rng.nextInt(BalanceConfig.renewalMaxYears),
              6,
              30,
            ),
          )
        : p.contract,
  );
}

/// Carries one club over the summer: retirements replaced from the academy,
/// expired contracts renewed, prize money, and for the managed club ([verdict]
/// set) the board's judgement of the season.
Club _newSeasonClub(
  Club club,
  LeagueOutcome? outcome,
  GameDate opening,
  int rest,
  Rng rng, {
  SeasonRecord? verdict,
}) {
  final year = opening.calendarDate.year;
  final retiring = <PlayerId>{};
  for (final p in club.squad) {
    final age = year - p.birthDate.calendarDate.year;
    if (age >= BalanceConfig.forcedRetirementAge ||
        (age >= BalanceConfig.retirementAge &&
            rng.chance(BalanceConfig.retirementChance))) {
      retiring.add(p.id);
    }
  }
  var intake = club;
  for (final p in club.squad) {
    if (retiring.contains(p.id)) {
      intake = intake.copyWith(
        squad: [...intake.squad, youthPlayer(intake, p.position, opening, rng)],
      );
    }
  }
  final squad = [
    for (final p in intake.squad)
      if (!retiring.contains(p.id)) _newSeasonPlayer(p, opening, rest, rng),
  ];
  if (squad.length > BalanceConfig.maxSquadSize) {
    final outfield = squad.where((p) => p.position != Position.gk).toList()
      ..sort(
        (a, b) => a.attributes
            .overall(a.position)
            .compareTo(b.attributes.overall(b.position)),
      );
    final released = {
      for (final p in outfield.take(squad.length - BalanceConfig.maxSquadSize))
        p.id,
    };
    squad.removeWhere((p) => released.contains(p.id));
  }
  final rank = outcome?.rankOf(club.id) ?? 0;
  final prize = outcome == null || rank == 0
      ? 0
      : BalanceConfig.prizeMoney(
          outcome.league.tier,
          outcome.table.length,
          rank,
        );
  final rose = rank == 1 || (outcome?.promoted.contains(club.id) ?? false),
      fell = outcome?.relegated.contains(club.id) ?? false;
  final swing = rose
      ? 1
      : fell
      ? -1
      : 0;
  final trust = verdict == null
      ? club.boardTrust
      : math.max(
          BalanceConfig.seasonStartTrustFloor,
          (club.boardTrust +
                  ((verdict.target - verdict.rank) *
                          BalanceConfig.verdictTrustStep)
                      .clamp(
                        -BalanceConfig.verdictTrustCap,
                        BalanceConfig.verdictTrustCap,
                      ))
              .clamp(0, 100),
        );
  final ready = ensureDepth(
    club.copyWith(
      squad: squad,
      budget: Money(amount: club.budget.amount + prize),
      reputation: (club.reputation + swing * BalanceConfig.reputationStep)
          .clamp(1, 100),
      fanSupport: (club.fanSupport + swing * BalanceConfig.seasonFanSwing)
          .clamp(0, 100),
      boardTrust: trust,
    ),
    opening,
    rng,
  );
  final ids = {for (final p in ready.squad) p.id};
  final keepLineup = verdict != null && validLineup(ready);
  final lineup = keepLineup ? ready.lineup : bestLineup(ready);
  final plan = ready.trainingPlan;
  final lined = ready.copyWith(
    lineup: () => lineup,
    trainingPlan: plan == null
        ? null
        : () => plan.copyWith(
            individuals: plan.individuals
                .where((i) => ids.contains(i.player))
                .toList(),
          ),
  );
  final tactic = lined.tactic;
  if (tactic == null ||
      [
        tactic.captain,
        tactic.penaltyTaker,
        tactic.freeKickTaker,
        tactic.cornerTaker,
      ].every(ids.contains)) {
    return lined;
  }
  final fallback = defaultTactic(lined);
  return lined.copyWith(
    tactic: () => tactic.copyWith(
      captain: ids.contains(tactic.captain) ? null : fallback.captain,
      penaltyTaker: ids.contains(tactic.penaltyTaker)
          ? null
          : fallback.penaltyTaker,
      freeKickTaker: ids.contains(tactic.freeKickTaker)
          ? null
          : fallback.freeKickTaker,
      cornerTaker: ids.contains(tactic.cornerTaker)
          ? null
          : fallback.cornerTaker,
    ),
  );
}

extension SeasonCycle on World {
  LeagueLeaders? leagueLeaders(Competition league, int Function(Player) count) {
    var highest = 0;
    final names = <String>[];
    for (final club in clubs.where((c) => league.members.contains(c.id))) {
      for (final player in club.squad) {
        final value = count(player);
        if (value <= 0 || value < highest) continue;
        if (value > highest) {
          highest = value;
          names.clear();
        }
        names.add('${player.name} (${club.shortName})');
      }
    }
    names.sort();
    return names.isEmpty ? null : LeagueLeaders(highest, names);
  }

  List<Competition> get leagues =>
      competitions.where((c) => c.kind == CompetitionKind.league).toList();

  /// True once every scheduled match has a result.
  bool get seasonFinished =>
      season.fixtures.isNotEmpty &&
      season.fixtures.every((f) => f.result != null);

  /// Final table of [league] with the clubs that move between tiers. Movement
  /// needs a neighbouring tier in the same country that exchanges as many
  /// clubs; without one (or with unknown tiers) nobody moves.
  LeagueOutcome outcomeOf(Competition league) {
    final rows = table(league);
    bool linked(int tier, int size, {required bool above}) =>
        size > 0 &&
        leagues.any(
          (l) =>
              l.country == league.country &&
              l.tier == tier &&
              (above ? l.relegate : l.promote) == size,
        );
    final up =
        league.tier > 1 && linked(league.tier - 1, league.promote, above: true)
        ? math.min(league.promote, rows.length)
        : 0;
    final down =
        league.tier > 0 &&
            linked(league.tier + 1, league.relegate, above: false)
        ? math.min(league.relegate, rows.length - up)
        : 0;
    return LeagueOutcome(
      league: league,
      table: rows,
      promoted: [for (final r in rows.take(up)) r.club],
      relegated: [for (final r in rows.skip(rows.length - down)) r.club],
    );
  }

  /// Closes the finished season and opens the next one: promotion and
  /// relegation, prize money, the board's verdict, retirements, contract
  /// renewals, a fresh schedule and an empty table.
  World startNextSeason() {
    if (!seasonFinished) throw StateError('Season still in progress');
    final outcomes = [for (final l in leagues) outcomeOf(l)];
    final year = season.startYear + 1;
    final opening = GameDate.calendar(year, BalanceConfig.seasonStartMonth, 1);
    final rest = math.max(0, opening.daysSinceEpoch - date.daysSinceEpoch);
    final root = Rng(seed).fork('season:$year');
    final moves = <ClubId, CompetitionId>{};
    for (final o in outcomes) {
      for (final (leaving, step) in [(o.promoted, -1), (o.relegated, 1)]) {
        if (leaving.isEmpty) continue;
        final target = leagues.firstWhere(
          (l) =>
              l.country == o.league.country && l.tier == o.league.tier + step,
        );
        for (final club in leaving) {
          moves[club] = target.id;
        }
      }
    }
    final own = outcomes.firstWhere(
      (o) => o.league.members.contains(manager.club),
    );
    final record = SeasonRecord(
      startYear: season.startYear,
      club: manager.club,
      competition: own.league.id,
      scorers: leagueLeaders(own.league, (p) => p.seasonGoals),
      assisters: leagueLeaders(own.league, (p) => p.seasonAssists),
      rank: own.rankOf(manager.club),
      points: own.table.firstWhere((r) => r.club == manager.club).points,
      target: targetRank,
      promoted: own.promoted.contains(manager.club),
      relegated: own.relegated.contains(manager.club),
    );
    final base = copyWith(
      date: opening,
      clubs: [
        for (final c in clubs)
          _newSeasonClub(
            c,
            outcomes.where((o) => o.league.members.contains(c.id)).firstOrNull,
            opening,
            rest,
            root.fork(c.id.value),
            verdict: c.id == manager.club ? record : null,
          ),
      ],
      competitions: [
        for (final c in competitions)
          c.kind == CompetitionKind.league
              ? c.copyWith(
                  members: [
                    for (final m in c.members)
                      if (!moves.containsKey(m)) m,
                    for (final e in moves.entries)
                      if (e.value == c.id) e.key,
                  ],
                )
              : c,
      ],
      office: Map<String, Object?>.of(office)
        ..removeWhere((key, _) => _seasonOfficeKeys.contains(key)),
      history: [...history, record]
          .skip(
            math.max(0, history.length + 1 - BalanceConfig.seasonHistoryLimit),
          )
          .toList(),
    );
    return base.copyWith(season: openSeason(base, year));
  }
}
