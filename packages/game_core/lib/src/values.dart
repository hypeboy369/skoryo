part of 'domain.dart';

class PlayerId extends DomainValue {
  PlayerId({required this.value}) {
    _require(value.trim().isNotEmpty, 'identifier');
  }
  final String value;

  PlayerId copyWith({String? value}) => PlayerId(value: value ?? this.value);
  @override
  Json toJson() => {'value': value};
  factory PlayerId.fromJson(Json json) =>
      PlayerId(value: json['value'] as String);
}

class ClubId extends DomainValue {
  ClubId({required this.value}) {
    _require(value.trim().isNotEmpty, 'identifier');
  }
  final String value;

  ClubId copyWith({String? value}) => ClubId(value: value ?? this.value);
  @override
  Json toJson() => {'value': value};
  factory ClubId.fromJson(Json json) => ClubId(value: json['value'] as String);
}

class CompetitionId extends DomainValue {
  CompetitionId({required this.value}) {
    _require(value.trim().isNotEmpty, 'identifier');
  }
  final String value;

  CompetitionId copyWith({String? value}) =>
      CompetitionId(value: value ?? this.value);
  @override
  Json toJson() => {'value': value};
  factory CompetitionId.fromJson(Json json) =>
      CompetitionId(value: json['value'] as String);
}

class GameDate extends DomainValue {
  const GameDate({required this.daysSinceEpoch});
  final int daysSinceEpoch;
  factory GameDate.calendar(int year, int month, int day) {
    final value = DateTime.utc(year, month, day);
    _require(
      value.year == year && value.month == month && value.day == day,
      'calendar date',
    );
    return GameDate(
      daysSinceEpoch:
          value.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay,
    );
  }
  DateTime get calendarDate => DateTime.fromMillisecondsSinceEpoch(
    daysSinceEpoch * Duration.millisecondsPerDay,
    isUtc: true,
  );
  int get seasonYear => calendarDate.month >= BalanceConfig.seasonStartMonth
      ? calendarDate.year
      : calendarDate.year - 1;
  int get seasonWeek =>
      (daysSinceEpoch -
              GameDate.calendar(
                seasonYear,
                BalanceConfig.seasonStartMonth,
                1,
              ).daysSinceEpoch) ~/
          7 +
      1;
  GameDate advance(int days) => GameDate(daysSinceEpoch: daysSinceEpoch + days);

  GameDate copyWith({int? daysSinceEpoch}) =>
      GameDate(daysSinceEpoch: daysSinceEpoch ?? this.daysSinceEpoch);
  @override
  Json toJson() => {'daysSinceEpoch': daysSinceEpoch};
  factory GameDate.fromJson(Json json) =>
      GameDate(daysSinceEpoch: json['daysSinceEpoch'] as int);
}

class Money extends DomainValue {
  const Money({required this.amount});
  final int amount;
  Money operator +(Money other) => Money(amount: amount + other.amount);
  Money operator -(Money other) => Money(amount: amount - other.amount);
  Money copyWith({int? amount}) => Money(amount: amount ?? this.amount);
  @override
  Json toJson() => {'amount': amount};
  factory Money.fromJson(Json json) => Money(amount: json['amount'] as int);
}
