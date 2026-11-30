import 'package:collection/collection.dart';
part 'balance.dart';

part 'values.dart';
part 'players.dart';
part 'clubs.dart';
part 'competitions.dart';

typedef Json = Map<String, Object?>;

abstract class DomainValue {
  const DomainValue();
  Json toJson();
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DomainValue &&
          runtimeType == other.runtimeType &&
          const DeepCollectionEquality().equals(toJson(), other.toJson());
  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(toJson()));
}

void _require(bool condition, String field) {
  if (!condition) throw ArgumentError('Invalid $field');
}

enum Position { gk, dl, dc, dr, dm, ml, mc, mr, aml, amc, amr, st }

enum Personality { leader, ambitious, calm, sensitive, professional }

enum Role { starter, rotation, reserve, prospect }

enum Formation { f442, f433, f4231, f4141, f451, f352, f343, f532 }

enum Mentality { veryDefensive, defensive, balanced, attacking, veryAttacking }

enum Press { low, medium, high }

enum Tempo { slow, normal, fast }

enum Width { narrow, normal, wide }

enum Passing { short, mixed, long }

enum BackLine { deep, normal, high }

enum Focus { attack, defense, fitness, tactics, rest }

enum Intensity { light, normal, intense }

enum AttributeGroup { physical, technical, mental, goalkeeping }

enum ManagerImage { modest, confident, strict }

enum CompetitionKind { league, cup }

enum Attribute {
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
}
