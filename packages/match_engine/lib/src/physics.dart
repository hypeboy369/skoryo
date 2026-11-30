import 'dart:math' as math;
import 'dart:typed_data';

const engineVersion = 4;

class EngineConfig {
  const EngineConfig({this.offsideEnabled = false, this.homeAdvantage = true});
  final bool offsideEnabled, homeAdvantage;
  static const tickRate = 60,
      halfTicks = 135 * tickRate,
      maxRestartTicks = 5 * tickRate,
      restartDelay = 30,
      substitutions = 5;
  static const dt = 1 / tickRate,
      length = 105.0,
      width = 68.0,
      goalWidth = 8.0,
      postRadius = .3,
      playerRadius = 1.1,
      ballRadius = .7,
      playerDamping = .96,
      ballDamping = .99,
      restitution = .5,
      minPass = 14.0,
      maxPass = 30.0,
      maxShot = 38.0,
      maxAcceleration = 32.0,
      areaDepth = 16.5,
      areaWidth = 40.32,
      centreRadius = 9.15,
      penaltySpot = 11.0;
  static double playerSpeed(int pace) => 6.5 + 3 * (pace.clamp(1, 99) - 1) / 98;
}

class Vec2 {
  const Vec2(this.x, this.y);
  final double x, y;
  static const zero = Vec2(0, 0);
  Vec2 operator +(Vec2 v) => Vec2(x + v.x, y + v.y);
  Vec2 operator -(Vec2 v) => Vec2(x - v.x, y - v.y);
  Vec2 operator *(double scale) => Vec2(x * scale, y * scale);
  double get length => math.sqrt(x * x + y * y);
  Vec2 limited(double limit) {
    final n = length;
    return n > limit ? this * (limit / n) : this;
  }
}

class Disc {
  Disc(
    this.position, {
    this.velocity = Vec2.zero,
    required this.radius,
    required this.inverseMass,
    required this.damping,
    this.restitution = EngineConfig.restitution,
  });
  factory Disc.player(Vec2 pos) => Disc(
    pos,
    radius: EngineConfig.playerRadius,
    inverseMass: 1,
    damping: EngineConfig.playerDamping,
  );
  factory Disc.ball(Vec2 pos) => Disc(
    pos,
    radius: EngineConfig.ballRadius,
    inverseMass: 4,
    damping: EngineConfig.ballDamping,
  );
  Vec2 position, velocity;
  final double radius, inverseMass, damping, restitution;
}

enum Boundary { touchline, goalLine, goal }

class Crossing {
  const Crossing(this.kind, this.point, this.side);
  final Boundary kind;
  final Vec2 point;
  final int side;
}

abstract final class Pitch {
  static const halfX = EngineConfig.length / 2, halfY = EngineConfig.width / 2;
  static bool penaltyArea(Vec2 p, int end) =>
      p.x * end >= halfX - EngineConfig.areaDepth &&
      p.x * end <= halfX &&
      p.y.abs() <= EngineConfig.areaWidth / 2;
  static bool centreCircle(Vec2 p) => p.length <= EngineConfig.centreRadius;
  static List<Disc> posts() => [
    for (final x in [-halfX, halfX])
      for (final y in [-EngineConfig.goalWidth / 2, EngineConfig.goalWidth / 2])
        Disc(
          Vec2(x, y),
          radius: EngineConfig.postRadius,
          inverseMass: 0,
          damping: 1,
        ),
  ];
  static Crossing? crossing(Vec2 a, Vec2 b) {
    double tx = double.infinity, ty = double.infinity;
    final sx = b.x < 0 ? -1 : 1, sy = b.y < 0 ? -1 : 1;
    if (b.x != a.x && b.x.abs() > halfX && a.x.abs() <= halfX) {
      tx = (sx * halfX - a.x) / (b.x - a.x);
    }
    if (b.y != a.y && b.y.abs() > halfY && a.y.abs() <= halfY) {
      ty = (sy * halfY - a.y) / (b.y - a.y);
    }
    if (!tx.isFinite && !ty.isFinite) return null;
    if (tx <= ty) {
      final y = a.y + (b.y - a.y) * tx;
      return Crossing(
        y.abs() < EngineConfig.goalWidth / 2
            ? Boundary.goal
            : Boundary.goalLine,
        Vec2(sx * halfX, y),
        sx,
      );
    }
    return Crossing(
      Boundary.touchline,
      Vec2(a.x + (b.x - a.x) * ty, sy * halfY),
      sy,
    );
  }
}

void applyKick(Disc ball, Vec2 direction, double speed) {
  final n = direction.length;
  ball.velocity = n == 0
      ? Vec2.zero
      : direction * (speed.clamp(0, EngineConfig.maxShot) / n);
}

void steer(Disc player, Vec2 desired, int pace) {
  final max = EngineConfig.playerSpeed(pace);
  player.velocity =
      (player.velocity +
              (desired.limited(max) - player.velocity).limited(
                EngineConfig.maxAcceleration * EngineConfig.dt,
              ))
          .limited(max);
}

bool resolveCollision(Disc a, Disc b) {
  final dx = b.position.x - a.position.x, dy = b.position.y - a.position.y;
  final r = a.radius + b.radius;
  if (dx.abs() >= r || dy.abs() >= r) return false;
  final d2 = dx * dx + dy * dy, sum = a.inverseMass + b.inverseMass;
  if (d2 >= r * r || sum == 0) return false;
  final d = math.sqrt(d2),
      nx = d == 0 ? 1.0 : dx / d,
      ny = d == 0 ? 0.0 : dy / d;
  final normal = Vec2(nx, ny), depth = (r - d) / sum;
  if (a.inverseMass > 0) {
    a.position = a.position - normal * (depth * a.inverseMass);
  }
  if (b.inverseMass > 0) {
    b.position = b.position + normal * (depth * b.inverseMass);
  }
  final closing =
      (b.velocity.x - a.velocity.x) * nx + (b.velocity.y - a.velocity.y) * ny;
  if (closing >= 0) return true;
  final impulse = -(1 + math.min(a.restitution, b.restitution)) * closing / sum;
  if (a.inverseMass > 0) {
    a.velocity = a.velocity - normal * (impulse * a.inverseMass);
  }
  if (b.inverseMass > 0) {
    b.velocity = b.velocity + normal * (impulse * b.inverseMass);
  }
  return true;
}

class PhysicsWorld {
  PhysicsWorld(this.ball, this.players);
  final Disc ball;
  final List<Disc> players;
  final posts = Pitch.posts();
  Disc? lastBallContact;
  void _advance(Disc d) {
    if (d.velocity.x == 0 && d.velocity.y == 0) return;
    d.velocity = d.velocity * d.damping;
    if (d.velocity.length < 1e-7) d.velocity = Vec2.zero;
    d.position = d.position + d.velocity * EngineConfig.dt;
  }

  Crossing? step() {
    lastBallContact = null;
    final old = ball.position;
    _advance(ball);
    for (final p in players) {
      _advance(p);
    }
    for (var i = 0; i < players.length; i++) {
      final p = players[i];
      for (var j = i + 1; j < players.length; j++) {
        resolveCollision(p, players[j]);
      }
      if (resolveCollision(p, ball)) lastBallContact = p;
      for (final post in posts) {
        resolveCollision(p, post);
      }
    }
    for (final post in posts) {
      resolveCollision(ball, post);
    }
    return Pitch.crossing(old, ball.position);
  }

  String stateHash() {
    final bytes = ByteData(8);
    var hash = 0;
    for (final disc in [ball, ...players]) {
      for (final n in [
        disc.position.x,
        disc.position.y,
        disc.velocity.x,
        disc.velocity.y,
      ]) {
        bytes.setFloat64(0, n, Endian.little);
        for (var i = 0; i < 8; i++) {
          hash = (hash * 31 + bytes.getUint8(i)).toUnsigned(32);
        }
      }
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }
}
