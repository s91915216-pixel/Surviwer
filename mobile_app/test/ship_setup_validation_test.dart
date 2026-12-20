import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surviwer/features/ships/domain/entities/ship.dart';

void main() {
  test(
    'missing vessel setup identifies only the actual required calculation fields',
    () {
      final ship = Ship.fromJson({
        'id': 'vessel-id',
        'name': 'MV Ocean Star',
        'lbp_m': 222,
        'lbm_m': 220,
        'lightship_mt': 7100,
      });
      expect(ship.hasValidParticulars, isFalse);
      expect(ship.missingCalculationFields, [
        'Forward draft-mark distance (m)',
        'Mid draft-mark distance (m)',
        'Aft draft-mark distance (m)',
      ]);
      expect(ship.length, '—');
      expect(ship.forwardMarkDistanceM.isNaN, isTrue);
    },
  );
  test(
    'explicit verified zero offsets remain distinct from missing offsets',
    () {
      const ship = Ship(
        id: 'vessel-id',
        name: 'Verified vessel',
        imo: '1234567',
        alignment: Alignment.topCenter,
        lbpM: 100,
        lbmM: 95,
        lightshipMt: 1000,
        forwardMarkDistanceM: 0,
        midMarkDistanceM: 0,
        aftMarkDistanceM: 0,
      );
      expect(ship.hasValidParticulars, isTrue);
      expect(ship.missingCalculationFields, isEmpty);
    },
  );
}
