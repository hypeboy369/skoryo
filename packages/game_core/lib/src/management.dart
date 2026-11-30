part of 'career.dart';

int matchRevenue(Club home, Club away, int ticket) {
  final occupancy =
      (.48 + .003 * home.fanSupport + .002 * away.reputation - .14 * ticket)
          .clamp(.15, 1.0);
  return (home.stadiumCapacity * occupancy * [9, 14, 21][ticket]).round();
}

/// Days out for a fresh injury: mostly knocks, sometimes weeks, rarely months.
int injuryLength(Rng rng, int medical) {
  final severity = rng.nextDouble();
  final base = severity < BalanceConfig.shortInjuryShare
      ? 3 + rng.nextInt(8)
      : severity < BalanceConfig.mediumInjuryShare
      ? 14 + rng.nextInt(29)
      : 60 + rng.nextInt(121);
  return (base / (1 + medical * BalanceConfig.medicalInjuryRelief)).round();
}

Club trainWeek(Club club, GameDate date, Rng rng) {
  final plan =
      club.trainingPlan ??
      TrainingPlan(
        focus: club.squad.where((p) => p.fitness < 80).length > 4
            ? Focus.rest
            : Focus.fitness,
        intensity: Intensity.normal,
        individuals: [],
      );
  final load = plan.intensity.index + 1;
  final squad = <Player>[];
  for (final p in club.squad) {
    if (p.injuryDays > 0) {
      squad.add(p);
      continue;
    }
    final attrs = p.attributes.toJson(),
        age = date.calendarDate.year - p.birthDate.calendarDate.year;
    final physical = [Attribute.pace, Attribute.stamina, Attribute.strength];
    final group = switch (plan.focus) {
      Focus.attack => [
        Attribute.shooting,
        Attribute.passing,
        Attribute.dribbling,
      ],
      Focus.defense => [
        Attribute.tackling,
        Attribute.positioning,
        Attribute.gkPositioning,
      ],
      Focus.fitness => physical,
      Focus.tactics => [Attribute.positioning, Attribute.composure],
      Focus.rest => <Attribute>[],
    };
    final individual = plan.individuals
        .where((i) => i.player == p.id)
        .firstOrNull;
    final target = [
      ...group,
      if (individual != null)
        ...switch (individual.group) {
          AttributeGroup.physical => physical,
          AttributeGroup.technical => [Attribute.shooting, Attribute.passing],
          AttributeGroup.mental => [Attribute.composure, Attribute.positioning],
          AttributeGroup.goalkeeping => [
            Attribute.handling,
            Attribute.reflexes,
          ],
        },
    ];
    final headroom =
        (p.potential - p.attributes.overall(p.position)).clamp(0, 35) / 35;
    final gain =
        (age < 24 ? 0.45 : .13) *
        headroom *
        (.6 + load * .35) *
        (1 + .12 * club.facilities.training) *
        (p.personality == Personality.professional ? 1.15 : 1) *
        (club.lineup?.starters.contains(p.id) == true ? 1 : .7);
    if (target.isNotEmpty && rng.chance(gain.clamp(0, 1))) {
      for (final a in target.toSet()) {
        attrs[a.name] = math.min(99, (attrs[a.name] as int) + 1);
      }
    }
    if (age >= 30 && rng.chance(.10)) {
      for (final a in physical) {
        attrs[a.name] = math.max(1, (attrs[a.name] as int) - 1);
      }
    }
    final injuryChance =
        (.002 +
            .003 * load +
            .00009 * p.injuryProneness +
            (100 - p.fitness) * .00015) *
        (plan.focus == Focus.rest ? 0.45 : 1);
    final days = rng.chance(injuryChance)
        ? injuryLength(rng, club.facilities.medical)
        : 0;
    squad.add(
      p.copyWith(
        attributes: PlayerAttributes.fromJson(attrs),
        injuryDays: days,
        fitness: (p.fitness + (plan.focus == Focus.rest ? 10 : -load * 2))
            .clamp(0, 100),
      ),
    );
  }
  return club.copyWith(
    squad: squad,
    tacticalFamiliarity:
        (club.tacticalFamiliarity + (plan.focus == Focus.tactics ? 2 : 0))
            .clamp(0, 100),
  );
}

extension ClubOffice on World {
  int get ticketLevel => office['ticket'] as int? ?? 1;
  int get targetRank => targetRankFor(managed, division);

  int targetRankFor(Club club, Competition league) {
    final teams = clubs.where((c) => league.members.contains(c.id)).toList()
      ..sort((a, b) => b.reputation.compareTo(a.reputation));
    return math.min(teams.length, teams.indexWhere((c) => c.id == club.id) + 3);
  }

  int get wageBudget =>
      math.max(0, managed.budget.amount ~/ 20 + managed.reputation * 900);
  bool get dismissed => (office['lowTrustWeeks'] as int? ?? 0) >= 4;
  World setTicket(int level) => copyWith(
    office: {...office, 'ticket': RangeError.checkValueInInterval(level, 0, 2)},
  );
  GameDate get sponsorDeadline => GameDate(
    daysSinceEpoch:
        office['sponsorDeadline'] as int? ??
        date.advance(BalanceConfig.sponsorOfferDays - 1).daysSinceEpoch,
  );

  World selectSponsor(int level, {bool byAssistant = false}) {
    RangeError.checkValueInInterval(level, 0, 2);
    if (office.containsKey('sponsor')) {
      throw StateError('Sponsor already selected');
    }
    final fee = [280000, 90000, 160000][level];
    return updateClub(
      managed.copyWith(budget: Money(amount: managed.budget.amount + fee)),
    ).copyWith(
      office: {
        ...office,
        'sponsor': level,
        'sponsorByAssistant': byAssistant,
        'income': (office['income'] as int? ?? 0) + fee,
      },
    );
  }

  World changeTactic(Tactic tactic) {
    final previous = managed.tactic ?? defaultTactic(managed);
    final drop = previous.formation != tactic.formation
        ? 6
        : previous == tactic
        ? 0
        : 2;
    return updateClub(
      managed.copyWith(
        tactic: () => tactic,
        tacticalFamiliarity: math.max(0, managed.tacticalFamiliarity - drop),
      ),
    );
  }

  World savePreset(String name) {
    final presets = Map<String, Object?>.of(office['presets'] as Json? ?? {});
    if (name.trim().isEmpty ||
        (!presets.containsKey(name) && presets.length >= 3)) {
      throw ArgumentError('Invalid preset');
    }
    presets[name] = (managed.tactic ?? defaultTactic(managed)).toJson();
    return copyWith(office: {...office, 'presets': presets});
  }

  int get pressCount => office['pressWeek'] == date.seasonWeek
      ? (office['pressCount'] as int? ?? 0)
      : 0;
  bool get pressAvailable =>
      pressCount < 2 && office['pressDay'] != date.daysSinceEpoch;
  World answerPress(int tone) {
    if (!pressAvailable) throw StateError('Press limit reached');
    RangeError.checkValueInInterval(tone, 0, 3);
    final base = [1, 2, -1, 0][tone];
    const effects = [
      [1, 1, 1],
      [1, 2, 1],
      [2, 1, 1],
      [1, 1, 2],
      [1, 1, 1],
    ];
    final updated = managed.copyWith(
      squad: [
        for (final p in managed.squad)
          p.copyWith(
            morale:
                (p.morale +
                        (tone == 3
                            ? 0
                            : base * effects[p.personality.index][tone]))
                    .clamp(0, 100),
          ),
      ],
      boardTrust: (managed.boardTrust + (tone == 0 ? 1 : 0)).clamp(0, 100),
    );
    return updateClub(updated).copyWith(
      manager: tone == 3
          ? manager
          : manager.copyWith(image: ManagerImage.values[tone]),
      office: {
        ...office,
        'pressWeek': date.seasonWeek,
        'pressCount': pressCount + 1,
        'pressDay': date.daysSinceEpoch,
        if (tone == 1) 'pledge': true,
      },
    );
  }
}
