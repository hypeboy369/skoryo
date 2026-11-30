@Tags(['slow'])
library;

import 'package:test/test.dart';
import '../bin/sim_bench.dart' show runScenario;

void main() {
  test(
    'fifty neutral matches sustain play and keep the teams spread',
    () {
      final r = runScenario('equal', 50);
      expect(r['invalidCoordinates'], 0);
      expect(r['forced'], 0);
      expect(r['goals'], inInclusiveRange(1, 5));
      expect(r['homePossession'], inInclusiveRange(.35, .65));
      expect(r['liveFraction'], greaterThan(.60));
      expect(r['nearestTeammate'], greaterThan(4));
      expect(r['noShots'], 0);
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
  test(
    '300-seed regression stays inside broad scoring and possession bounds',
    () {
      final r = runScenario('equal', 300);
      expect(r['goals'], inInclusiveRange(1.0, 5.0));
      expect(r['homePossession'], inInclusiveRange(.35, .65));
      expect(r['invalidCoordinates'], 0);
      expect(r['forced'], 0);
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
