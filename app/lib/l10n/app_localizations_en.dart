// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Skoryo';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get switchLanguage => 'Switch to Turkish';

  @override
  String get home => 'Home';

  @override
  String get squad => 'Squad';

  @override
  String get tactic => 'Tactics';

  @override
  String get transfer => 'Transfers';

  @override
  String get club => 'Club';

  @override
  String get clubName => 'Çınarlı FC';

  @override
  String get initials => 'ÇF';

  @override
  String get gameDate => '1 July';

  @override
  String get budget => 'Budget';

  @override
  String get sampleBudget => '₺2,500,000';

  @override
  String get advance => 'Continue';

  @override
  String get emptyHome =>
      'Your decisions will appear here when your career begins.';

  @override
  String get emptySquad => 'Your squad has no players yet.';

  @override
  String get emptyTactic => 'No tactic selected yet.';

  @override
  String get emptyTransfer => 'No active offers.';

  @override
  String get emptyClub => 'Club details will appear when your career begins.';

  @override
  String get lightMode => 'Switch to light theme';

  @override
  String get darkMode => 'Switch to dark theme';

  @override
  String get gallery => 'Component gallery';

  @override
  String get condition => 'Fitness';

  @override
  String get morale => 'Morale';

  @override
  String get rating => 'Overall';

  @override
  String get sampleName => 'Sample player';

  @override
  String get position => 'Central midfielder';

  @override
  String get press => 'Pressing';

  @override
  String get low => 'Low';

  @override
  String get medium => 'Medium';

  @override
  String get high => 'High';

  @override
  String get lowHint => 'Conserves energy.';

  @override
  String get mediumHint => 'Balances effort.';

  @override
  String get highHint => 'Wins the ball more often and costs energy.';

  @override
  String get talk => 'Team talk';

  @override
  String get talkBody => 'What will you say at half-time?';

  @override
  String get calm => 'Calm them down';

  @override
  String get motivate => 'Motivate';

  @override
  String get demand => 'Demand more';

  @override
  String get delegateChoice => 'Let the assistant decide';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get career => 'Career';

  @override
  String get managerProfile => 'Manager profile';

  @override
  String get choosePortrait => 'Choose a portrait';

  @override
  String get viewClubs => 'View clubs';

  @override
  String get startingStrength => 'Starting XI strength';

  @override
  String get boardGoal => 'Board target';

  @override
  String get worldSettings => 'World settings';

  @override
  String topRank(int rank) {
    return 'Top $rank';
  }

  @override
  String portraitNumber(int number) {
    return 'Portrait $number';
  }

  @override
  String seasonContributions(int goals, int assists) {
    return 'This season: $goals goals · $assists assists';
  }

  @override
  String get topScorers => 'Top scorer';

  @override
  String get topAssisters => 'Assist leader';

  @override
  String get newCareer => 'New career';

  @override
  String get managerName => 'Manager name';

  @override
  String get worldSeed => 'World seed';

  @override
  String get chooseLeague => 'Choose league';

  @override
  String get chooseClub => 'Choose club';

  @override
  String get startCareer => 'Start career';

  @override
  String get nextMatch => 'Next match';

  @override
  String get matchDay => 'Go to match day';

  @override
  String get playMatch => 'Play match';

  @override
  String get fullStandings => 'Full standings';

  @override
  String get playedShort => 'Pld';

  @override
  String get goalDifferenceShort => 'GD';

  @override
  String get pointsShort => 'Pts';

  @override
  String tableRecord(int wins, int draws, int losses) {
    return '$wins wins · $draws draws · $losses losses';
  }

  @override
  String tableGoals(int scored, int conceded) {
    return 'Goals for: $scored · Goals against: $conceded';
  }

  @override
  String get standings => 'Standings';

  @override
  String get points => 'Points';

  @override
  String get saveGame => 'Save';

  @override
  String get loadGame => 'Load';

  @override
  String get slot => 'Save slot';

  @override
  String get emptySlot => 'This slot is empty.';

  @override
  String get storageError => 'Unable to read or write the save.';

  @override
  String get invalidInput => 'Enter a manager name and an integer seed.';

  @override
  String get training => 'Training';

  @override
  String get trainingFocus => 'Training focus';

  @override
  String get intensity => 'Intensity';

  @override
  String get assistant => 'Delegate to assistant';

  @override
  String get financials => 'Finances';

  @override
  String get trust => 'Board trust';

  @override
  String get fans => 'Fan support';

  @override
  String get price => 'Ticket price';

  @override
  String get sponsor => 'Choose sponsor';

  @override
  String offerDeadline(String day) {
    return 'Reply by $day';
  }

  @override
  String get offerDefault =>
      'If the offer expires, your assistant accepts the fixed fee.';

  @override
  String get assistantSponsor => 'Your assistant accepted the fixed fee.';

  @override
  String get fixedDeal => 'Guaranteed income';

  @override
  String get bonusDeal => 'Win bonuses';

  @override
  String get shortDeal => 'Short term';

  @override
  String get income => 'Income';

  @override
  String get payroll => 'Payroll';

  @override
  String get pressRoom => 'Press room';

  @override
  String get targetRankLabel => 'Target position';

  @override
  String get squadSelection => 'Starting XI and bench';

  @override
  String get autoLineup => 'Best XI';

  @override
  String get invalidLineup =>
      'A match needs 11 eligible starters and 9 substitutes.';

  @override
  String get formationLabel => 'Formation';

  @override
  String get lineupFit => 'Tactical familiarity';

  @override
  String get preset => 'Tactical preset';

  @override
  String get attributes => 'Attributes';

  @override
  String get quickMatch => 'Quick match';

  @override
  String get pitchTab => 'Pitch';

  @override
  String get statsTab => 'Statistics';

  @override
  String get playersTab => 'Players';

  @override
  String get skipMatch => 'Skip to result';

  @override
  String get endReport => 'Match report';

  @override
  String get shots => 'Shots';

  @override
  String get passes => 'Passes';

  @override
  String get recoveries => 'Recoveries';

  @override
  String get continueCareer => 'Return to career';

  @override
  String get halfTimeTalk => 'Half-time talk';

  @override
  String get keepCalm => 'Calm them down';

  @override
  String get inspire => 'Inspire';

  @override
  String get challenge => 'Challenge';

  @override
  String get substitute => 'Substitute';

  @override
  String get pressShout => 'Increase pressure';

  @override
  String get holdShout => 'Keep the ball';

  @override
  String get wideShout => 'Use the wings';

  @override
  String get retreatShout => 'Drop back';

  @override
  String get seasonOver => 'League season complete.';

  @override
  String get alreadyAnswered => 'Press conference complete.';

  @override
  String get loadAuto => 'Load autosave';

  @override
  String get sortBy => 'Sort by';

  @override
  String get playerAge => 'Age';

  @override
  String get marketValue => 'Value';

  @override
  String get playerWage => 'Weekly wage';

  @override
  String get seasonTarget => 'Season objective';

  @override
  String get dismissal => 'The board has ended your contract.';

  @override
  String get takeJob => 'Job offers';

  @override
  String get homeSide => 'Home';

  @override
  String get awaySide => 'Away';

  @override
  String get availability => 'Availability';

  @override
  String get injured => 'Injured';

  @override
  String get suspended => 'Suspended';

  @override
  String get teamTalkSkip => 'Skip talk';

  @override
  String get loadFailed => 'Unable to open career.';

  @override
  String get back => 'Back';

  @override
  String get slotSwap => 'Select two players to swap.';

  @override
  String get intensityHint =>
      'Intense sessions increase growth and injury risk.';

  @override
  String get tacticHint =>
      'Changing formation costs 6 familiarity points. Changing settings costs 2.';

  @override
  String get pressHint => 'Up to two interviews per week.';

  @override
  String get seasonMatchReports => 'This season’s match reports';

  @override
  String unreadReports(int count) {
    return 'Unread reports: $count';
  }

  @override
  String get firstReportHint =>
      'Your first result will appear here after the match.';

  @override
  String get markReportRead => 'Mark as read';

  @override
  String get inbox => 'Inbox';

  @override
  String get replayLabel => 'Replay';

  @override
  String get matchSpeed => 'Match speed';

  @override
  String get focusOptions => 'Attack,Defence,Fitness,Tactics,Rest';

  @override
  String get loadOptions => 'Light,Normal,Intense';

  @override
  String get priceOptions => 'Economy,Standard,Premium';

  @override
  String get settingsTitles => 'Mentality,Press,Tempo,Width,Passing,Back line';

  @override
  String get mentalityOptions =>
      'Very defensive,Defensive,Balanced,Attacking,Very attacking';

  @override
  String get pressOptions => 'Low,Medium,High';

  @override
  String get tempoOptions => 'Slow,Normal,Fast';

  @override
  String get widthOptions => 'Narrow,Normal,Wide';

  @override
  String get passingOptions => 'Short,Mixed,Long';

  @override
  String get lineOptions => 'Deep,Normal,High';

  @override
  String get attributeNames =>
      'Pace,Stamina,Strength,Passing,Shooting,Dribbling,Tackling,Positioning,Composure,Reflexes,Keeper positioning,Handling';

  @override
  String get eventNames =>
      'Goal,Corner,Substitution,Kick-off,Shot on target,Shot off target,Save,Foul,Yellow card,Red card,Offside,Injury,Penalty,Penalty missed,Half-time,Full-time';

  @override
  String get finalRank => 'Final position';

  @override
  String get champion => 'Champion';

  @override
  String get promotedClubs => 'Promoted';

  @override
  String get relegatedClubs => 'Relegated';

  @override
  String get nextSeason => 'Start next season';

  @override
  String get seasonHistory => 'Season history';

  @override
  String get promotedLabel => 'Promoted';

  @override
  String get relegatedLabel => 'Relegated';

  @override
  String get yellowCards => 'Yellow cards';

  @override
  String get daysUnit => 'days';

  @override
  String get matchesUnit => 'matches';
}
