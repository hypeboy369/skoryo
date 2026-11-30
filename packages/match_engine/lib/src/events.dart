part of 'match.dart';

sealed class MatchEvent {
  const MatchEvent(this.minute, this.player);
  final int minute;
  final String? player;
}

class Goal extends MatchEvent {
  const Goal(super.minute, super.player, this.team, this.ownGoal, this.assist);
  final Team team;
  final bool ownGoal;
  final String? assist;
}

class Corner extends MatchEvent {
  const Corner(super.minute, super.player, this.team);
  final Team team;
}

class SubstitutionMade extends MatchEvent {
  const SubstitutionMade(super.minute, super.player, this.outId);
  final String outId;
}

class KickOff extends MatchEvent {
  const KickOff(super.minute, super.player);
}

class ShotOnTarget extends MatchEvent {
  const ShotOnTarget(super.minute, super.player);
}

class ShotOffTarget extends MatchEvent {
  const ShotOffTarget(super.minute, super.player);
}

class Save extends MatchEvent {
  const Save(super.minute, super.player);
}

class Foul extends MatchEvent {
  const Foul(super.minute, super.player);
}

class YellowCard extends MatchEvent {
  const YellowCard(super.minute, super.player);
}

class RedCard extends MatchEvent {
  const RedCard(super.minute, super.player);
}

class Offside extends MatchEvent {
  const Offside(super.minute, super.player);
}

class Injury extends MatchEvent {
  const Injury(super.minute, super.player);
}

class PenaltyAwarded extends MatchEvent {
  const PenaltyAwarded(super.minute, super.player);
}

class PenaltyMissed extends MatchEvent {
  const PenaltyMissed(super.minute, super.player);
}

class HalfTime extends MatchEvent {
  const HalfTime(int minute) : super(minute, null);
}

class FullTime extends MatchEvent {
  const FullTime(int minute) : super(minute, null);
}

sealed class MatchCommand {
  const MatchCommand(this.team);
  final Team team;
}

class ChangeTactic extends MatchCommand {
  const ChangeTactic(super.team, this.settings);
  final Map<String, String> settings;
}

class QuickShout extends MatchCommand {
  const QuickShout(super.team, this.shout);
  final Shout shout;
}

class ApplyMoraleDelta extends MatchCommand {
  const ApplyMoraleDelta(super.team, this.delta);
  final int delta;
}

class Substitution extends MatchCommand {
  const Substitution(super.team, this.outId, this.inId);
  final String outId, inId;
}
