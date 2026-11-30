import 'package:game_core/game_core.dart';
import 'package:test/test.dart';

void main() {
  test('32-bit reference sequence from seed one', () {
    final rng = Rng(1);
    expect(List.generate(5, (_) => (rng.nextDouble() * 4294967296).toInt()), [
      270369,
      67634689,
      2647435461,
      307599695,
      2398689233,
    ]);
  });
  test('named streams are reproducible and independent of consumption', () {
    final a = Rng(99), b = Rng(99);
    final first = a.fork('league');
    a.nextInt(100);
    a.fork('cup').nextDouble();
    final second = b.fork('league'), third = a.fork('league');
    for (var i = 0; i < 128; i++) {
      final n = first.nextInt(101);
      expect(second.nextInt(101), n);
      expect(third.nextInt(101), n);
    }
    expect(a.fork('cup').nextDouble(), isNot(a.fork('league').nextDouble()));
  });
  test('samples only supported outcomes', () {
    final rng = Rng(0);
    expect(rng.chance(0), isFalse);
    expect(rng.chance(1), isTrue);
    expect(rng.pick(['a']), 'a');
    expect(rng.weightedPick({'a': 0, 'b': 2}), 'b');
    expect(rng.normal(4, 0), 4);
    expect(() => rng.weightedPick({'a': -1}), throwsArgumentError);
    expect(() => rng.nextInt(0), throwsRangeError);
  });
}
