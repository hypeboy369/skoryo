part of 'domain.dart';

class PlayerAttributes extends DomainValue {
  PlayerAttributes({
    required this.pace,
    required this.stamina,
    required this.strength,
    required this.passing,
    required this.shooting,
    required this.dribbling,
    required this.tackling,
    required this.positioning,
    required this.composure,
    required this.reflexes,
    required this.gkPositioning,
    required this.handling,
  }) {
    _require(
      [
        pace,
        stamina,
        strength,
        passing,
        shooting,
        dribbling,
        tackling,
        positioning,
        composure,
        reflexes,
        gkPositioning,
        handling,
      ].every(
        (v) =>
            v >= BalanceConfig.minAttribute && v <= BalanceConfig.maxAttribute,
      ),
      'attributes',
    );
  }
  final int pace;
  final int stamina;
  final int strength;
  final int passing;
  final int shooting;
  final int dribbling;
  final int tackling;
  final int positioning;
  final int composure;
  final int reflexes;
  final int gkPositioning;
  final int handling;

  PlayerAttributes copyWith({
    int? pace,
    int? stamina,
    int? strength,
    int? passing,
    int? shooting,
    int? dribbling,
    int? tackling,
    int? positioning,
    int? composure,
    int? reflexes,
    int? gkPositioning,
    int? handling,
  }) => PlayerAttributes(
    pace: pace ?? this.pace,
    stamina: stamina ?? this.stamina,
    strength: strength ?? this.strength,
    passing: passing ?? this.passing,
    shooting: shooting ?? this.shooting,
    dribbling: dribbling ?? this.dribbling,
    tackling: tackling ?? this.tackling,
    positioning: positioning ?? this.positioning,
    composure: composure ?? this.composure,
    reflexes: reflexes ?? this.reflexes,
    gkPositioning: gkPositioning ?? this.gkPositioning,
    handling: handling ?? this.handling,
  );
  @override
  Json toJson() => {
    'pace': pace,
    'stamina': stamina,
    'strength': strength,
    'passing': passing,
    'shooting': shooting,
    'dribbling': dribbling,
    'tackling': tackling,
    'positioning': positioning,
    'composure': composure,
    'reflexes': reflexes,
    'gkPositioning': gkPositioning,
    'handling': handling,
  };
  factory PlayerAttributes.fromJson(Json json) => PlayerAttributes(
    pace: json['pace'] as int,
    stamina: json['stamina'] as int,
    strength: json['strength'] as int,
    passing: json['passing'] as int,
    shooting: json['shooting'] as int,
    dribbling: json['dribbling'] as int,
    tackling: json['tackling'] as int,
    positioning: json['positioning'] as int,
    composure: json['composure'] as int,
    reflexes: json['reflexes'] as int,
    gkPositioning: json['gkPositioning'] as int,
    handling: json['handling'] as int,
  );
}

class Contract extends DomainValue {
  const Contract({required this.wage, required this.end, required this.role});
  final Money wage;
  final GameDate end;
  final Role role;

  Contract copyWith({Money? wage, GameDate? end, Role? role}) => Contract(
    wage: wage ?? this.wage,
    end: end ?? this.end,
    role: role ?? this.role,
  );
  @override
  Json toJson() => {
    'wage': wage.toJson(),
    'end': end.toJson(),
    'role': role.name,
  };
  factory Contract.fromJson(Json json) => Contract(
    wage: Money.fromJson(json['wage'] as Json),
    end: GameDate.fromJson(json['end'] as Json),
    role: Role.values.byName(json['role'] as String),
  );
}

class Player extends DomainValue {
  Player({
    required this.id,
    required this.name,
    required this.birthDate,
    required this.nationality,
    required this.position,
    required List<Position> secondaryPositions,
    required this.attributes,
    required this.personality,
    required this.potential,
    required this.consistency,
    required this.injuryProneness,
    required this.fitness,
    required this.morale,
    required List<double> form,
    required this.injuryDays,
    required this.suspensionMatches,
    required this.contract,
    this.marketValue = const Money(amount: 0),
    this.yellowCards = 0,
    this.seasonGoals = 0,
    this.seasonAssists = 0,
  }) : secondaryPositions = List.unmodifiable(secondaryPositions),
       form = List.unmodifiable(form) {
    _require(
      secondaryPositions.length <= 2 &&
          !secondaryPositions.contains(position) &&
          secondaryPositions.toSet().length == secondaryPositions.length,
      'secondary positions',
    );
    _require(
      form.length <= 5 && form.every((v) => v.isFinite && v >= 0 && v <= 10),
      'form',
    );
    _require(
      [
        potential,
        consistency,
        injuryProneness,
        fitness,
        morale,
      ].every((v) => v >= 0 && v <= 100),
      'player levels',
    );
    _require(seasonGoals >= 0 && seasonAssists >= 0, 'season totals');
    _require(
      injuryDays >= 0 && suspensionMatches >= 0 && yellowCards >= 0,
      'availability',
    );
  }
  final PlayerId id;
  final String name;
  final GameDate birthDate;
  final String nationality;
  final Position position;
  final List<Position> secondaryPositions;
  final PlayerAttributes attributes;
  final Personality personality;
  final int potential;
  final int consistency;
  final int injuryProneness;
  final int fitness;
  final int morale;
  final List<double> form;
  final int injuryDays;
  final int suspensionMatches;
  final Contract contract;
  final Money marketValue;

  /// Yellow cards collected in the current season (drives suspensions).
  final int yellowCards;
  final int seasonGoals;
  final int seasonAssists;

  Player copyWith({
    PlayerId? id,
    String? name,
    GameDate? birthDate,
    String? nationality,
    Position? position,
    List<Position>? secondaryPositions,
    PlayerAttributes? attributes,
    Personality? personality,
    int? potential,
    int? consistency,
    int? injuryProneness,
    int? fitness,
    int? morale,
    List<double>? form,
    int? injuryDays,
    int? suspensionMatches,
    Contract? contract,
    Money? marketValue,
    int? yellowCards,
    int? seasonGoals,
    int? seasonAssists,
  }) => Player(
    id: id ?? this.id,
    name: name ?? this.name,
    birthDate: birthDate ?? this.birthDate,
    nationality: nationality ?? this.nationality,
    position: position ?? this.position,
    secondaryPositions: secondaryPositions ?? this.secondaryPositions,
    attributes: attributes ?? this.attributes,
    personality: personality ?? this.personality,
    potential: potential ?? this.potential,
    consistency: consistency ?? this.consistency,
    injuryProneness: injuryProneness ?? this.injuryProneness,
    fitness: fitness ?? this.fitness,
    morale: morale ?? this.morale,
    form: form ?? this.form,
    injuryDays: injuryDays ?? this.injuryDays,
    suspensionMatches: suspensionMatches ?? this.suspensionMatches,
    contract: contract ?? this.contract,
    marketValue: marketValue ?? this.marketValue,
    yellowCards: yellowCards ?? this.yellowCards,
    seasonGoals: seasonGoals ?? this.seasonGoals,
    seasonAssists: seasonAssists ?? this.seasonAssists,
  );
  @override
  Json toJson() => {
    'id': id.toJson(),
    'name': name,
    'birthDate': birthDate.toJson(),
    'nationality': nationality,
    'position': position.name,
    'secondaryPositions': secondaryPositions.map((item) => item.name).toList(),
    'attributes': attributes.toJson(),
    'personality': personality.name,
    'potential': potential,
    'consistency': consistency,
    'injuryProneness': injuryProneness,
    'fitness': fitness,
    'morale': morale,
    'form': form,
    'injuryDays': injuryDays,
    'suspensionMatches': suspensionMatches,
    'contract': contract.toJson(),
    'marketValue': marketValue.toJson(),
    'yellowCards': yellowCards,
    'seasonGoals': seasonGoals,
    'seasonAssists': seasonAssists,
  };
  factory Player.fromJson(Json json) => Player(
    id: PlayerId.fromJson(json['id'] as Json),
    name: json['name'] as String,
    birthDate: GameDate.fromJson(json['birthDate'] as Json),
    nationality: json['nationality'] as String,
    position: Position.values.byName(json['position'] as String),
    secondaryPositions: (json['secondaryPositions'] as List<Object?>)
        .map((item) => Position.values.byName(item as String))
        .toList(),
    attributes: PlayerAttributes.fromJson(json['attributes'] as Json),
    personality: Personality.values.byName(json['personality'] as String),
    potential: json['potential'] as int,
    consistency: json['consistency'] as int,
    injuryProneness: json['injuryProneness'] as int,
    fitness: json['fitness'] as int,
    morale: json['morale'] as int,
    form: (json['form'] as List<Object?>)
        .map((item) => (item as num).toDouble())
        .toList(),
    injuryDays: json['injuryDays'] as int,
    suspensionMatches: json['suspensionMatches'] as int,
    contract: Contract.fromJson(json['contract'] as Json),
    marketValue: json['marketValue'] == null
        ? const Money(amount: 0)
        : Money.fromJson(json['marketValue'] as Json),
    yellowCards: json['yellowCards'] as int? ?? 0,
    seasonGoals: json['seasonGoals'] as int? ?? 0,
    seasonAssists: json['seasonAssists'] as int? ?? 0,
  );
}
