part of 'domain.dart';

class Competition extends DomainValue {
  Competition({
    required this.id,
    required this.name,
    required this.kind,
    required List<ClubId> members,
    this.country = '',
    this.tier = 0,
    this.promote = 0,
    this.relegate = 0,
  }) : members = List.unmodifiable(members) {
    _require(tier >= 0 && promote >= 0 && relegate >= 0, 'competition rules');
  }
  final CompetitionId id;
  final String name;
  final CompetitionKind kind;
  final List<ClubId> members;

  /// Pyramid data from the data pack; zero means "no movement" (old saves).
  final String country;
  final int tier;
  final int promote;
  final int relegate;

  Competition copyWith({
    CompetitionId? id,
    String? name,
    CompetitionKind? kind,
    List<ClubId>? members,
    String? country,
    int? tier,
    int? promote,
    int? relegate,
  }) => Competition(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    members: members ?? this.members,
    country: country ?? this.country,
    tier: tier ?? this.tier,
    promote: promote ?? this.promote,
    relegate: relegate ?? this.relegate,
  );
  @override
  Json toJson() => {
    'id': id.toJson(),
    'name': name,
    'kind': kind.name,
    'members': members.map((item) => item.toJson()).toList(),
    'country': country,
    'tier': tier,
    'promote': promote,
    'relegate': relegate,
  };
  factory Competition.fromJson(Json json) => Competition(
    id: CompetitionId.fromJson(json['id'] as Json),
    name: json['name'] as String,
    kind: CompetitionKind.values.byName(json['kind'] as String),
    members: (json['members'] as List<Object?>)
        .map((item) => ClubId.fromJson(item as Json))
        .toList(),
    country: json['country'] as String? ?? '',
    tier: json['tier'] as int? ?? 0,
    promote: json['promote'] as int? ?? 0,
    relegate: json['relegate'] as int? ?? 0,
  );
}

class MatchSummary extends DomainValue {
  MatchSummary({required this.homeGoals, required this.awayGoals}) {
    _require(homeGoals >= 0 && awayGoals >= 0, 'score');
  }
  final int homeGoals;
  final int awayGoals;

  MatchSummary copyWith({int? homeGoals, int? awayGoals}) => MatchSummary(
    homeGoals: homeGoals ?? this.homeGoals,
    awayGoals: awayGoals ?? this.awayGoals,
  );
  @override
  Json toJson() => {'homeGoals': homeGoals, 'awayGoals': awayGoals};
  factory MatchSummary.fromJson(Json json) => MatchSummary(
    homeGoals: json['homeGoals'] as int,
    awayGoals: json['awayGoals'] as int,
  );
}

class Fixture extends DomainValue {
  Fixture({
    required this.competition,
    required this.date,
    required this.home,
    required this.away,
    this.result,
    this.reportRead = false,
  }) {
    _require(home != away, 'fixture opponents');
  }
  final CompetitionId competition;
  final GameDate date;
  final ClubId home;
  final ClubId away;
  final MatchSummary? result;
  final bool reportRead;

  Fixture copyWith({
    CompetitionId? competition,
    GameDate? date,
    ClubId? home,
    ClubId? away,
    MatchSummary? Function()? result,
    bool? reportRead,
  }) => Fixture(
    competition: competition ?? this.competition,
    date: date ?? this.date,
    home: home ?? this.home,
    away: away ?? this.away,
    reportRead: reportRead ?? this.reportRead,
    result: result == null ? this.result : result(),
  );
  @override
  Json toJson() => {
    'competition': competition.toJson(),
    'date': date.toJson(),
    'home': home.toJson(),
    'away': away.toJson(),
    'result': result?.toJson(),
    if (reportRead) 'reportRead': true,
  };
  factory Fixture.fromJson(Json json) => Fixture(
    competition: CompetitionId.fromJson(json['competition'] as Json),
    date: GameDate.fromJson(json['date'] as Json),
    home: ClubId.fromJson(json['home'] as Json),
    away: ClubId.fromJson(json['away'] as Json),
    reportRead: json['reportRead'] as bool? ?? false,
    result: json['result'] == null
        ? null
        : MatchSummary.fromJson(json['result'] as Json),
  );
}

class LeagueTableRow extends DomainValue {
  const LeagueTableRow({
    required this.club,
    required this.wins,
    required this.draws,
    required this.losses,
    required this.goalsFor,
    required this.goalsAgainst,
  });
  final ClubId club;
  final int wins;
  final int draws;
  final int losses;
  final int goalsFor;
  final int goalsAgainst;
  int get points => 3 * wins + draws;
  int get played => wins + draws + losses;
  LeagueTableRow copyWith({
    ClubId? club,
    int? wins,
    int? draws,
    int? losses,
    int? goalsFor,
    int? goalsAgainst,
  }) => LeagueTableRow(
    club: club ?? this.club,
    wins: wins ?? this.wins,
    draws: draws ?? this.draws,
    losses: losses ?? this.losses,
    goalsFor: goalsFor ?? this.goalsFor,
    goalsAgainst: goalsAgainst ?? this.goalsAgainst,
  );
  @override
  Json toJson() => {
    'club': club.toJson(),
    'wins': wins,
    'draws': draws,
    'losses': losses,
    'goalsFor': goalsFor,
    'goalsAgainst': goalsAgainst,
  };
  factory LeagueTableRow.fromJson(Json json) => LeagueTableRow(
    club: ClubId.fromJson(json['club'] as Json),
    wins: json['wins'] as int,
    draws: json['draws'] as int,
    losses: json['losses'] as int,
    goalsFor: json['goalsFor'] as int,
    goalsAgainst: json['goalsAgainst'] as int,
  );
}

class Season extends DomainValue {
  Season({
    required this.startYear,
    required List<Fixture> fixtures,
    required List<LeagueTableRow> standings,
  }) : fixtures = List.unmodifiable(fixtures),
       standings = List.unmodifiable(standings);
  final int startYear;
  final List<Fixture> fixtures;
  final List<LeagueTableRow> standings;

  Season copyWith({
    int? startYear,
    List<Fixture>? fixtures,
    List<LeagueTableRow>? standings,
  }) => Season(
    startYear: startYear ?? this.startYear,
    fixtures: fixtures ?? this.fixtures,
    standings: standings ?? this.standings,
  );
  @override
  Json toJson() => {
    'startYear': startYear,
    'fixtures': fixtures.map((item) => item.toJson()).toList(),
    'standings': standings.map((item) => item.toJson()).toList(),
  };
  factory Season.fromJson(Json json) => Season(
    startYear: json['startYear'] as int,
    fixtures: (json['fixtures'] as List<Object?>)
        .map((item) => Fixture.fromJson(item as Json))
        .toList(),
    standings: (json['standings'] as List<Object?>)
        .map((item) => LeagueTableRow.fromJson(item as Json))
        .toList(),
  );
}

/// Shared league award. Names are captured before summer retirements.
class LeagueLeaders extends DomainValue {
  LeagueLeaders(this.total, Iterable<String> names)
    : names = List.unmodifiable(names);
  final int total;
  final List<String> names;

  @override
  Json toJson() => {'total': total, 'names': names};
  factory LeagueLeaders.fromJson(Json json) => LeagueLeaders(
    json['total'] as int,
    (json['names'] as List).cast<String>(),
  );
}

/// One finished season of the managed club, kept for the career history.
class SeasonRecord extends DomainValue {
  SeasonRecord({
    required this.startYear,
    required this.club,
    required this.competition,
    required this.rank,
    required this.points,
    required this.target,
    this.promoted = false,
    this.relegated = false,
    this.scorers,
    this.assisters,
  }) {
    _require(rank >= 1 && target >= 1 && points >= 0, 'season record');
    _require(!(promoted && relegated), 'season movement');
  }
  final int startYear;
  final ClubId club;
  final CompetitionId competition;
  final int rank;
  final int points;
  final int target;
  final bool promoted;
  final bool relegated;
  final LeagueLeaders? scorers, assisters;
  bool get champion => rank == 1;
  bool get targetMet => rank <= target;

  SeasonRecord copyWith({
    int? startYear,
    ClubId? club,
    CompetitionId? competition,
    int? rank,
    int? points,
    int? target,
    bool? promoted,
    bool? relegated,
    LeagueLeaders? scorers,
    LeagueLeaders? assisters,
  }) => SeasonRecord(
    startYear: startYear ?? this.startYear,
    club: club ?? this.club,
    competition: competition ?? this.competition,
    rank: rank ?? this.rank,
    points: points ?? this.points,
    target: target ?? this.target,
    promoted: promoted ?? this.promoted,
    relegated: relegated ?? this.relegated,
    scorers: scorers ?? this.scorers,
    assisters: assisters ?? this.assisters,
  );
  @override
  Json toJson() => {
    'startYear': startYear,
    'club': club.toJson(),
    'competition': competition.toJson(),
    'rank': rank,
    'points': points,
    'target': target,
    if (scorers != null) 'scorers': scorers!.toJson(),
    if (assisters != null) 'assisters': assisters!.toJson(),
    'promoted': promoted,
    'relegated': relegated,
  };
  factory SeasonRecord.fromJson(Json json) => SeasonRecord(
    startYear: json['startYear'] as int,
    club: ClubId.fromJson(json['club'] as Json),
    competition: CompetitionId.fromJson(json['competition'] as Json),
    rank: json['rank'] as int,
    points: json['points'] as int,
    target: json['target'] as int,
    scorers: json['scorers'] == null
        ? null
        : LeagueLeaders.fromJson(json['scorers'] as Json),
    assisters: json['assisters'] == null
        ? null
        : LeagueLeaders.fromJson(json['assisters'] as Json),
    promoted: json['promoted'] as bool? ?? false,
    relegated: json['relegated'] as bool? ?? false,
  );
}

class World extends DomainValue {
  World({
    required this.seed,
    required this.date,
    required List<Club> clubs,
    required this.manager,
    required List<Competition> competitions,
    required this.season,
    Json office = const {},
    List<SeasonRecord> history = const [],
  }) : office = Map.unmodifiable(office),
       clubs = List.unmodifiable(clubs),
       competitions = List.unmodifiable(competitions),
       history = List.unmodifiable(history);
  final Json office;
  final int seed;
  final GameDate date;
  final List<Club> clubs;
  final Manager manager;
  final List<Competition> competitions;
  final Season season;

  /// Finished seasons of the manager, oldest first.
  final List<SeasonRecord> history;

  World copyWith({
    Json? office,
    int? seed,
    GameDate? date,
    List<Club>? clubs,
    Manager? manager,
    List<Competition>? competitions,
    Season? season,
    List<SeasonRecord>? history,
  }) => World(
    office: office ?? this.office,
    seed: seed ?? this.seed,
    date: date ?? this.date,
    clubs: clubs ?? this.clubs,
    manager: manager ?? this.manager,
    competitions: competitions ?? this.competitions,
    season: season ?? this.season,
    history: history ?? this.history,
  );
  @override
  Json toJson() => {
    'office': office,
    'seed': seed,
    'date': date.toJson(),
    'clubs': clubs.map((item) => item.toJson()).toList(),
    'manager': manager.toJson(),
    'competitions': competitions.map((item) => item.toJson()).toList(),
    'season': season.toJson(),
    'history': history.map((item) => item.toJson()).toList(),
  };
  factory World.fromJson(Json json) => World(
    office: json['office'] as Json? ?? const {},
    seed: json['seed'] as int,
    date: GameDate.fromJson(json['date'] as Json),
    clubs: (json['clubs'] as List<Object?>)
        .map((item) => Club.fromJson(item as Json))
        .toList(),
    manager: Manager.fromJson(json['manager'] as Json),
    competitions: (json['competitions'] as List<Object?>)
        .map((item) => Competition.fromJson(item as Json))
        .toList(),
    season: Season.fromJson(json['season'] as Json),
    history: (json['history'] as List<Object?>? ?? const [])
        .map((item) => SeasonRecord.fromJson(item as Json))
        .toList(),
  );
}

class SaveGame extends DomainValue {
  const SaveGame({
    required this.saveVersion,
    required this.label,
    required this.world,
  });
  final int saveVersion;
  final String label;
  final World world;

  SaveGame copyWith({int? saveVersion, String? label, World? world}) =>
      SaveGame(
        saveVersion: saveVersion ?? this.saveVersion,
        label: label ?? this.label,
        world: world ?? this.world,
      );
  @override
  Json toJson() => {
    'saveVersion': saveVersion,
    'label': label,
    'world': world.toJson(),
  };
  factory SaveGame.fromJson(Json json) => SaveGame(
    saveVersion: json['saveVersion'] as int,
    label: json['label'] as String,
    world: World.fromJson(json['world'] as Json),
  );
}
