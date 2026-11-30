import 'package:match_engine/match_engine.dart';
import 'package:test/test.dart';

void main() {
  test('2000 scripted steps keep a stable state hash', () {
    final ball = Disc.ball(Vec2.zero),
        p = Disc.player(const Vec2(3, 0)),
        world = PhysicsWorld(ball, [p]);
    for (var i = 0; i < 2000; i++) {
      if (i % 211 == 0) applyKick(ball, Vec2(i.isEven ? 1 : -1, .1), 18);
      steer(p, Vec2(i % 200 < 100 ? 4 : -4, 0), 70);
      world.step();
    }
    expect(world.stateHash(), '50591160');
  });
  test(
    'equal discs separate and conserve momentum; coincident centers stay finite',
    () {
      final a = Disc.player(Vec2.zero)..velocity = const Vec2(2, 0),
          b = Disc.player(const Vec2(1, 0));
      resolveCollision(a, b);
      expect((a.position - b.position).length, closeTo(2.2, 1e-9));
      expect(a.velocity.x + b.velocity.x, closeTo(2, 1e-9));
      b.position = a.position;
      resolveCollision(a, b);
      expect(b.position.x.isFinite, isTrue);
    },
  );
  test('maximum speed shot, touchline, post bounce and damping', () {
    final ball = Disc.ball(const Vec2(52, 0)), world = PhysicsWorld(ball, []);
    applyKick(ball, const Vec2(1, 0), 38);
    expect(world.step()!.kind, Boundary.goal);
    ball.position = const Vec2(0, 33.8);
    applyKick(ball, const Vec2(0, 1), 38);
    expect(world.step()!.kind, Boundary.touchline);
    ball.position = const Vec2(51.3, 4);
    applyKick(ball, const Vec2(1, 0), 38);
    expect(world.step(), isNull);
    expect(ball.velocity.x, isNegative);
    for (var i = 0; i < 3000; i++) {
      world.step();
    }
    expect(ball.velocity.length, 0);
    expect(
      Pitch.crossing(Vec2.zero, const Vec2(120, 100))!.kind,
      Boundary.touchline,
    );
  });
}
