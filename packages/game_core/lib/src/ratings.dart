import 'domain.dart';

extension Ratings on PlayerAttributes {
  int value(Attribute key) => switch (key) {
    Attribute.pace => pace,
    Attribute.stamina => stamina,
    Attribute.strength => strength,
    Attribute.passing => passing,
    Attribute.shooting => shooting,
    Attribute.dribbling => dribbling,
    Attribute.tackling => tackling,
    Attribute.positioning => positioning,
    Attribute.composure => composure,
    Attribute.reflexes => reflexes,
    Attribute.gkPositioning => gkPositioning,
    Attribute.handling => handling,
  };
  int overall(Position position) {
    final weights = BalanceConfig.overallWeights(position);
    return (weights.entries.fold(0, (sum, e) => sum + value(e.key) * e.value) /
            weights.values.reduce((a, b) => a + b))
        .round();
  }
}

int _line(Position p) => switch (p) {
  Position.gk => 0,
  Position.dl || Position.dc || Position.dr => 1,
  Position.dm || Position.mc || Position.ml || Position.mr => 2,
  Position.aml || Position.amc || Position.amr => 3,
  Position.st => 4,
};

double positionFit(Player player, Position position) {
  if (player.position == position) return 1;
  if (player.secondaryPositions.contains(position)) {
    return BalanceConfig.secondaryPosition;
  }
  return _line(player.position) == _line(position)
      ? BalanceConfig.sameLine
      : BalanceConfig.differentLine;
}

double effectiveAttribute(
  Player player,
  Attribute attribute,
  Position position, {
  required int familiarity,
  int? homeSupport,
  double talkEffect = 0,
}) {
  RangeError.checkValueInInterval(familiarity, 0, 100);
  if (homeSupport != null) RangeError.checkValueInInterval(homeSupport, 0, 100);
  if (!talkEffect.isFinite) throw ArgumentError.value(talkEffect);
  final physical =
      attribute == Attribute.pace ||
      attribute == Attribute.stamina ||
      attribute == Attribute.strength;
  final floor = physical
      ? BalanceConfig.physicalFitnessFloor
      : BalanceConfig.otherFitnessFloor;
  final fitness = floor + (1 - floor) * player.fitness / 100;
  final morale =
      BalanceConfig.moraleFloor +
      (BalanceConfig.moraleCeiling - BalanceConfig.moraleFloor) *
          player.morale /
          100;
  final fit =
      BalanceConfig.familiarityFloor +
      (1 - BalanceConfig.familiarityFloor) * familiarity / 100;
  final home = homeSupport == null
      ? 1.0
      : 1 +
            BalanceConfig.homeMin +
            (BalanceConfig.homeMax - BalanceConfig.homeMin) * homeSupport / 100;
  return player.attributes.value(attribute) *
      positionFit(player, position) *
      fitness *
      morale *
      fit *
      home *
      (1 +
          talkEffect.clamp(
            -BalanceConfig.maxTalkEffect,
            BalanceConfig.maxTalkEffect,
          ));
}
