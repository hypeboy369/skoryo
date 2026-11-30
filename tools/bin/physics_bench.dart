import 'dart:io';
import 'package:match_engine/match_engine.dart';

void main() {
  final world = PhysicsWorld(Disc.ball(Vec2.zero), [
    for (var i = 0; i < 22; i++)
      Disc.player(Vec2((i % 11 - 5) * 8.0, i < 11 ? -15 : 15)),
  ]);
  for (var i = 0; i < 2000; i++) {
    world.step();
  }
  final timer = Stopwatch()..start();
  for (var i = 0; i < 16200; i++) {
    world.step();
  }
  timer.stop();
  stdout.writeln(
    '23 discs, 16200 ticks: ${timer.elapsedMicroseconds / 1000} ms',
  );
}
