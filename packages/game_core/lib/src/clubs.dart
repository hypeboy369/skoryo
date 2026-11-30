part of 'domain.dart';

class Tactic extends DomainValue {
  const Tactic({
    required this.formation,
    required this.mentality,
    required this.press,
    required this.tempo,
    required this.width,
    required this.passing,
    required this.backLine,
    required this.captain,
    required this.penaltyTaker,
    required this.freeKickTaker,
    required this.cornerTaker,
  });
  final Formation formation;
  final Mentality mentality;
  final Press press;
  final Tempo tempo;
  final Width width;
  final Passing passing;
  final BackLine backLine;
  final PlayerId captain;
  final PlayerId penaltyTaker;
  final PlayerId freeKickTaker;
  final PlayerId cornerTaker;

  Tactic copyWith({
    Formation? formation,
    Mentality? mentality,
    Press? press,
    Tempo? tempo,
    Width? width,
    Passing? passing,
    BackLine? backLine,
    PlayerId? captain,
    PlayerId? penaltyTaker,
    PlayerId? freeKickTaker,
    PlayerId? cornerTaker,
  }) => Tactic(
    formation: formation ?? this.formation,
    mentality: mentality ?? this.mentality,
    press: press ?? this.press,
    tempo: tempo ?? this.tempo,
    width: width ?? this.width,
    passing: passing ?? this.passing,
    backLine: backLine ?? this.backLine,
    captain: captain ?? this.captain,
    penaltyTaker: penaltyTaker ?? this.penaltyTaker,
    freeKickTaker: freeKickTaker ?? this.freeKickTaker,
    cornerTaker: cornerTaker ?? this.cornerTaker,
  );
  @override
  Json toJson() => {
    'formation': formation.name,
    'mentality': mentality.name,
    'press': press.name,
    'tempo': tempo.name,
    'width': width.name,
    'passing': passing.name,
    'backLine': backLine.name,
    'captain': captain.toJson(),
    'penaltyTaker': penaltyTaker.toJson(),
    'freeKickTaker': freeKickTaker.toJson(),
    'cornerTaker': cornerTaker.toJson(),
  };
  factory Tactic.fromJson(Json json) => Tactic(
    formation: Formation.values.byName(json['formation'] as String),
    mentality: Mentality.values.byName(json['mentality'] as String),
    press: Press.values.byName(json['press'] as String),
    tempo: Tempo.values.byName(json['tempo'] as String),
    width: Width.values.byName(json['width'] as String),
    passing: Passing.values.byName(json['passing'] as String),
    backLine: BackLine.values.byName(json['backLine'] as String),
    captain: PlayerId.fromJson(json['captain'] as Json),
    penaltyTaker: PlayerId.fromJson(json['penaltyTaker'] as Json),
    freeKickTaker: PlayerId.fromJson(json['freeKickTaker'] as Json),
    cornerTaker: PlayerId.fromJson(json['cornerTaker'] as Json),
  );
}

class Lineup extends DomainValue {
  Lineup({required List<PlayerId> starters, required List<PlayerId> bench})
    : starters = List.unmodifiable(starters),
      bench = List.unmodifiable(bench) {
    _require(
      starters.length == BalanceConfig.starters &&
          bench.length == BalanceConfig.bench &&
          {...starters, ...bench}.length == starters.length + bench.length,
      'lineup',
    );
  }
  final List<PlayerId> starters;
  final List<PlayerId> bench;

  Lineup copyWith({List<PlayerId>? starters, List<PlayerId>? bench}) =>
      Lineup(starters: starters ?? this.starters, bench: bench ?? this.bench);
  @override
  Json toJson() => {
    'starters': starters.map((item) => item.toJson()).toList(),
    'bench': bench.map((item) => item.toJson()).toList(),
  };
  factory Lineup.fromJson(Json json) => Lineup(
    starters: (json['starters'] as List<Object?>)
        .map((item) => PlayerId.fromJson(item as Json))
        .toList(),
    bench: (json['bench'] as List<Object?>)
        .map((item) => PlayerId.fromJson(item as Json))
        .toList(),
  );
}

class IndividualProgram extends DomainValue {
  const IndividualProgram({required this.player, required this.group});
  final PlayerId player;
  final AttributeGroup group;

  IndividualProgram copyWith({PlayerId? player, AttributeGroup? group}) =>
      IndividualProgram(
        player: player ?? this.player,
        group: group ?? this.group,
      );
  @override
  Json toJson() => {'player': player.toJson(), 'group': group.name};
  factory IndividualProgram.fromJson(Json json) => IndividualProgram(
    player: PlayerId.fromJson(json['player'] as Json),
    group: AttributeGroup.values.byName(json['group'] as String),
  );
}

class TrainingPlan extends DomainValue {
  TrainingPlan({
    required this.focus,
    required this.intensity,
    required List<IndividualProgram> individuals,
  }) : individuals = List.unmodifiable(individuals) {
    _require(
      individuals.length <= BalanceConfig.individualLimit &&
          individuals.map((p) => p.player).toSet().length == individuals.length,
      'individual programs',
    );
  }
  final Focus focus;
  final Intensity intensity;
  final List<IndividualProgram> individuals;

  TrainingPlan copyWith({
    Focus? focus,
    Intensity? intensity,
    List<IndividualProgram>? individuals,
  }) => TrainingPlan(
    focus: focus ?? this.focus,
    intensity: intensity ?? this.intensity,
    individuals: individuals ?? this.individuals,
  );
  @override
  Json toJson() => {
    'focus': focus.name,
    'intensity': intensity.name,
    'individuals': individuals.map((item) => item.toJson()).toList(),
  };
  factory TrainingPlan.fromJson(Json json) => TrainingPlan(
    focus: Focus.values.byName(json['focus'] as String),
    intensity: Intensity.values.byName(json['intensity'] as String),
    individuals: (json['individuals'] as List<Object?>)
        .map((item) => IndividualProgram.fromJson(item as Json))
        .toList(),
  );
}

class Facilities extends DomainValue {
  Facilities({
    required this.stadium,
    required this.training,
    required this.youth,
    required this.medical,
  }) {
    _require(
      [
        stadium,
        training,
        youth,
        medical,
      ].every((v) => v >= 1 && v <= BalanceConfig.maxFacilityLevel),
      'facility level',
    );
  }
  final int stadium;
  final int training;
  final int youth;
  final int medical;

  Facilities copyWith({
    int? stadium,
    int? training,
    int? youth,
    int? medical,
  }) => Facilities(
    stadium: stadium ?? this.stadium,
    training: training ?? this.training,
    youth: youth ?? this.youth,
    medical: medical ?? this.medical,
  );
  @override
  Json toJson() => {
    'stadium': stadium,
    'training': training,
    'youth': youth,
    'medical': medical,
  };
  factory Facilities.fromJson(Json json) => Facilities(
    stadium: json['stadium'] as int,
    training: json['training'] as int,
    youth: json['youth'] as int,
    medical: json['medical'] as int,
  );
}

class Club extends DomainValue {
  Club({
    required this.id,
    required this.name,
    required this.shortName,
    required this.primaryColor,
    required this.secondaryColor,
    required this.reputation,
    this.stadiumCapacity = 0,
    required this.budget,
    required this.facilities,
    required this.fanSupport,
    required this.boardTrust,
    required this.tacticalFamiliarity,
    required List<Player> squad,
    this.tactic,
    this.lineup,
    this.trainingPlan,
  }) : squad = List.unmodifiable(squad) {
    _require(
      [
        fanSupport,
        boardTrust,
        tacticalFamiliarity,
        reputation,
      ].every((v) => v >= 0 && v <= 100),
      'club levels',
    );
  }
  final ClubId id;
  final String name;
  final String shortName;
  final int primaryColor;
  final int secondaryColor;
  final int reputation;
  final int stadiumCapacity;
  final Money budget;
  final Facilities facilities;
  final int fanSupport;
  final int boardTrust;
  final int tacticalFamiliarity;
  final List<Player> squad;
  final Tactic? tactic;
  final Lineup? lineup;
  final TrainingPlan? trainingPlan;

  Club copyWith({
    ClubId? id,
    String? name,
    String? shortName,
    int? primaryColor,
    int? secondaryColor,
    int? reputation,
    int? stadiumCapacity,
    Money? budget,
    Facilities? facilities,
    int? fanSupport,
    int? boardTrust,
    int? tacticalFamiliarity,
    List<Player>? squad,
    Tactic? Function()? tactic,
    Lineup? Function()? lineup,
    TrainingPlan? Function()? trainingPlan,
  }) => Club(
    id: id ?? this.id,
    name: name ?? this.name,
    shortName: shortName ?? this.shortName,
    primaryColor: primaryColor ?? this.primaryColor,
    secondaryColor: secondaryColor ?? this.secondaryColor,
    reputation: reputation ?? this.reputation,
    stadiumCapacity: stadiumCapacity ?? this.stadiumCapacity,
    budget: budget ?? this.budget,
    facilities: facilities ?? this.facilities,
    fanSupport: fanSupport ?? this.fanSupport,
    boardTrust: boardTrust ?? this.boardTrust,
    tacticalFamiliarity: tacticalFamiliarity ?? this.tacticalFamiliarity,
    squad: squad ?? this.squad,
    tactic: tactic == null ? this.tactic : tactic(),
    lineup: lineup == null ? this.lineup : lineup(),
    trainingPlan: trainingPlan == null ? this.trainingPlan : trainingPlan(),
  );
  @override
  Json toJson() => {
    'id': id.toJson(),
    'name': name,
    'shortName': shortName,
    'primaryColor': primaryColor,
    'secondaryColor': secondaryColor,
    'reputation': reputation,
    'stadiumCapacity': stadiumCapacity,
    'budget': budget.toJson(),
    'facilities': facilities.toJson(),
    'fanSupport': fanSupport,
    'boardTrust': boardTrust,
    'tacticalFamiliarity': tacticalFamiliarity,
    'squad': squad.map((item) => item.toJson()).toList(),
    'tactic': tactic?.toJson(),
    'lineup': lineup?.toJson(),
    'trainingPlan': trainingPlan?.toJson(),
  };
  factory Club.fromJson(Json json) => Club(
    id: ClubId.fromJson(json['id'] as Json),
    name: json['name'] as String,
    shortName: json['shortName'] as String,
    primaryColor: json['primaryColor'] as int,
    secondaryColor: json['secondaryColor'] as int,
    reputation: json['reputation'] as int,
    stadiumCapacity: json['stadiumCapacity'] as int? ?? 0,
    budget: Money.fromJson(json['budget'] as Json),
    facilities: Facilities.fromJson(json['facilities'] as Json),
    fanSupport: json['fanSupport'] as int,
    boardTrust: json['boardTrust'] as int,
    tacticalFamiliarity: json['tacticalFamiliarity'] as int,
    squad: (json['squad'] as List<Object?>)
        .map((item) => Player.fromJson(item as Json))
        .toList(),
    tactic: json['tactic'] == null
        ? null
        : Tactic.fromJson(json['tactic'] as Json),
    lineup: json['lineup'] == null
        ? null
        : Lineup.fromJson(json['lineup'] as Json),
    trainingPlan: json['trainingPlan'] == null
        ? null
        : TrainingPlan.fromJson(json['trainingPlan'] as Json),
  );
}

class Manager extends DomainValue {
  const Manager({
    required this.name,
    required this.club,
    required this.image,
    this.avatar = 0,
  });
  final String name;
  final ClubId club;
  final ManagerImage image;
  final int avatar;

  Manager copyWith({
    String? name,
    ClubId? club,
    ManagerImage? image,
    int? avatar,
  }) => Manager(
    name: name ?? this.name,
    club: club ?? this.club,
    image: image ?? this.image,
    avatar: avatar ?? this.avatar,
  );
  @override
  Json toJson() => {
    'name': name,
    'club': club.toJson(),
    'image': image.name,
    'avatar': avatar,
  };
  factory Manager.fromJson(Json json) => Manager(
    name: json['name'] as String,
    club: ClubId.fromJson(json['club'] as Json),
    avatar: json['avatar'] as int? ?? 0,
    image: ManagerImage.values.byName(json['image'] as String),
  );
}
