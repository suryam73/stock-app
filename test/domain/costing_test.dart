import 'package:cloth_stock/domain/costing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('G1 FIFO sale cost', () {
    test('12 pieces from A10@75 then B10@90 cost 930', () {
      final alloc = allocateFifo(const [
        CostLot(qtyMilli: 10 * 1000, unitCostPaise: 75 * 100),
        CostLot(qtyMilli: 10 * 1000, unitCostPaise: 90 * 100),
      ], 12 * 1000);
      expect(alloc, isNotNull);
      expect(alloc!.costPaise, 93000);
      expect(alloc.slices.length, 2);
      expect(alloc.slices[0].qtyMilli, 10 * 1000);
      expect(alloc.slices[1].qtyMilli, 2 * 1000);
      // 8 pieces remain in B.
      final left = 20 * 1000 - alloc.qtyMilli;
      expect(left, 8 * 1000);
    });
  });

  group('G2 good return reverses newest slices first', () {
    test('3 good return restores 2 from B and 1 from A, cost 255', () {
      const slices = [
        CostSlice(qtyMilli: 10 * 1000, unitCostPaise: 7500),
        CostSlice(qtyMilli: 2 * 1000, unitCostPaise: 9000),
      ];
      final take = takeBackFromSlices(slices, 3 * 1000, good: true);
      expect(take.costPaise, 25500);
      expect(take.slices.first.qtyMilli, 2 * 1000);
      expect(take.slices.first.unitCostPaise, 9000);
      expect(take.slices.last.qtyMilli, 1 * 1000);
      expect(take.slices.last.unitCostPaise, 7500);
      // Sales 1800 minus refund 450 minus cost left in goods 675 = 675.
      final gross =
          (1800 * 100) - (450 * 100) - (93000 - take.costPaise);
      expect(gross, 67500);
    });
  });

  group('G3 damaged return', () {
    test('cost is not put back', () {
      const slices = [CostSlice(qtyMilli: 9 * 1000, unitCostPaise: 7500)];
      final take = takeBackFromSlices(slices, 1 * 1000, good: false);
      expect(take.costPaise, 0);
      expect(take.slices.single.qtyMilli, 1000);
    });
  });

  test('G4 pay later balance', () {
    expect(owedPaise(totalPaise: 100000, paidPaise: 40000), 60000);
    expect(owedPaise(totalPaise: 100000, paidPaise: 100000), 0);
  });

  test('G5 below-cost loss', () {
    expect(lossPerUnitPaise(7500, 6000), 1500);
    expect(lossPerUnitPaise(7500, 9000), 0);
  });

  test('G6 open bills reserve stock', () {
    expect(availableForSale(8 * 1000, 5 * 1000), 3 * 1000);
    expect(availableForSale(8 * 1000, 9 * 1000), 0);
  });

  test('G8 landed cost spreads extra cost', () {
    expect(landedUnitCostPaise(qtyMilli: 20 * 1000, itemCostPaise: 10000, extraPaise: 20000), 11000);
  });

  test('extra cost shares add up exactly', () {
    final shares = spreadExtraPaise([10000, 20000, 30000], 100);
    expect(shares.fold<int>(0, (a, b) => a + b), 100);
  });
}
