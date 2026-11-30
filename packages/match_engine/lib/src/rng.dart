import 'dart:math' as math;

/// Deterministic xorshift32 stream. Named children depend on the original seed.
class Rng {
  Rng(int seed)
    : _seed = seed.toUnsigned(32),
      _state = seed.toUnsigned(32) == 0 ? 0x9e3779b9 : seed.toUnsigned(32);
  final int _seed;
  int _state;
  static const _range = 4294967296;
  int _next() {
    var x = _state;
    x = (x ^ (x << 13)).toUnsigned(32);
    x = (x ^ (x >>> 17)).toUnsigned(32);
    return _state = (x ^ (x << 5)).toUnsigned(32);
  }

  double nextDouble() => _next() / _range;
  int nextInt(int max) {
    RangeError.checkValueInInterval(max, 1, _range - 1);
    // The nonzero generator has 2^32 - 1 distinct outputs.
    final limit = (_range - 1) - (_range - 1) % max;
    int n;
    do {
      n = _next() - 1;
    } while (n >= limit);
    return n % max;
  }

  bool chance(double p) {
    if (!p.isFinite || p < 0 || p > 1) throw RangeError.value(p, 'p');
    return nextDouble() < p;
  }

  T pick<T>(List<T> items) => items[nextInt(items.length)];
  T weightedPick<T>(Map<T, double> weights) {
    var total = 0.0;
    for (final w in weights.values) {
      if (!w.isFinite || w < 0) throw ArgumentError.value(w, 'weight');
      total += w;
    }
    if (total <= 0 || !total.isFinite) {
      throw ArgumentError.value(total, 'total');
    }
    var target = nextDouble() * total;
    for (final item in weights.entries) {
      if (target < item.value) return item.key;
      target -= item.value;
    }
    return weights.entries.lastWhere((entry) => entry.value > 0).key;
  }

  double normal(double mean, double sd) {
    if (!mean.isFinite || !sd.isFinite || sd < 0) {
      throw ArgumentError('Invalid normal distribution');
    }
    return mean +
        sd *
            math.sqrt(-2 * math.log(nextDouble())) *
            math.cos(2 * math.pi * nextDouble());
  }

  Rng fork(String label) {
    var hash = _seed;
    for (final unit in label.codeUnits) {
      hash = (hash + unit).toUnsigned(32);
      hash = (hash + (hash << 10)).toUnsigned(32);
      hash = (hash ^ (hash >>> 6)).toUnsigned(32);
    }
    hash = (hash + (hash << 3)).toUnsigned(32);
    hash = (hash ^ (hash >>> 11)).toUnsigned(32);
    return Rng((hash + (hash << 15)).toUnsigned(32));
  }
}
