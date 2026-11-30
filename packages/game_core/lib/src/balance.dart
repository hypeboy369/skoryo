part of 'domain.dart';

abstract final class BalanceConfig {
  static const minAttribute = 1,
      maxAttribute = 99,
      starters = 11,
      bench = 9,
      individualLimit = 3,
      maxFacilityLevel = 5;
  static const startingYear = 2026,
      baseRosterSize = 24,
      extraForwardReputation = 60;
  static int generatedSquadSize(int reputation) =>
      baseRosterSize + (reputation >= extraForwardReputation ? 1 : 0);
  static const sponsorOfferDays = 7;
  static const seasonStartMonth = 7;
  static const secondaryPosition = .95, sameLine = .88, differentLine = .75;
  static const physicalFitnessFloor = .70,
      otherFitnessFloor = .90,
      moraleFloor = .95,
      moraleCeiling = 1.05,
      familiarityFloor = .92;
  static const homeMin = .01, homeMax = .03, maxTalkEffect = .03;

  // Squad depth: every club must always be able to name a full match sheet.
  static const maxSquadSize = 30,
      matchKeepers = 2,
      youthMinAge = 17,
      youthAgeSpread = 3,
      youthRatingGap = 14,
      youthAttributeSpread = 9,
      youthPotentialBase = 10,
      youthPotentialSpread = 18,
      youthContractYears = 3,
      newPlayerMorale = 65,
      consistencyFloor = 40,
      consistencySpread = 60,
      injuryPronenessSpread = 70;

  // Match aftermath: fatigue, cards, bans and knocks.
  static const simulatedFitnessCost = 9,
      yellowCardLimit = 4,
      secondYellowBan = 1,
      straightRedBan = 2,
      returnFitness = 65,
      winMorale = 2,
      pledgeMorale = 4;
  static const staminaFitnessCost = .08,
      simulatedYellowChance = .085,
      simulatedRedChance = .004,
      simulatedAssistChance = .70,
      matchInjuryBase = .004,
      matchInjuryProneness = .00006,
      matchInjuryFatigue = .00015,
      shortInjuryShare = .76,
      mediumInjuryShare = .96,
      medicalInjuryRelief = .06;

  // Season rollover: prize money, board verdict, ageing and renewals.
  static const prizePerPlace = 45000,
      championBonus = 250000,
      verdictTrustStep = 3,
      verdictTrustCap = 15,
      seasonStartTrustFloor = 35,
      retirementAge = 35,
      forcedRetirementAge = 38,
      renewalMaxYears = 3,
      reputationStep = 1,
      seasonHistoryLimit = 30;
  static const lowerTierPrizeShare = .45, retirementChance = .45;
  static const seasonFanSwing = 3, wageFactor = 1, valueFactor = 100;

  /// Wage and market value follow the squared rating, as in world generation.
  static int wageFor(int rating) => rating * rating * wageFactor;
  static int valueFor(int rating) => rating * rating * valueFactor;

  /// Relative likelihood that a goal is scored from a position.
  static double scorerWeight(Position position) => switch (position) {
    Position.st => 5.0,
    Position.aml || Position.amc || Position.amr => 3.0,
    Position.ml || Position.mc || Position.mr => 1.5,
    Position.dm || Position.dc => .7,
    Position.dl || Position.dr => .5,
    Position.gk => .02,
  };
  static int prizeMoney(int tier, int teams, int rank) =>
      (((teams - rank + 1) * prizePerPlace + (rank == 1 ? championBonus : 0)) *
              (tier <= 1 ? 1 : lowerTierPrizeShare))
          .round();
  static Map<Attribute, int> overallWeights(Position position) =>
      switch (position) {
        Position.gk => const {
          Attribute.reflexes: 4,
          Attribute.gkPositioning: 3,
          Attribute.handling: 3,
        },
        Position.dc => const {
          Attribute.tackling: 4,
          Attribute.positioning: 3,
          Attribute.strength: 3,
        },
        Position.dl || Position.dr => const {
          Attribute.tackling: 4,
          Attribute.pace: 3,
          Attribute.stamina: 2,
          Attribute.passing: 1,
        },
        Position.dm => const {
          Attribute.positioning: 3,
          Attribute.tackling: 3,
          Attribute.passing: 3,
          Attribute.stamina: 1,
        },
        Position.mc => const {
          Attribute.passing: 4,
          Attribute.positioning: 3,
          Attribute.stamina: 2,
          Attribute.composure: 1,
        },
        Position.ml || Position.mr => const {
          Attribute.passing: 3,
          Attribute.pace: 3,
          Attribute.stamina: 2,
          Attribute.dribbling: 2,
        },
        Position.aml || Position.amr => const {
          Attribute.dribbling: 4,
          Attribute.pace: 3,
          Attribute.passing: 2,
          Attribute.shooting: 1,
        },
        Position.amc => const {
          Attribute.passing: 4,
          Attribute.dribbling: 3,
          Attribute.composure: 2,
          Attribute.shooting: 1,
        },
        Position.st => const {
          Attribute.shooting: 4,
          Attribute.positioning: 3,
          Attribute.composure: 2,
          Attribute.pace: 1,
        },
      };
}
