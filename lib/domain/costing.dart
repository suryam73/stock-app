/// Pure money and stock rules. This file must not import Flutter.
///
/// Money is integer paise. Quantities are integer thousandths (2.5 m = 2500).
library;

int lineTotalPaise(int unitPricePaise, int qtyMilli) =>
    (unitPricePaise * qtyMilli / 1000).round();

int perUnitPaise(int totalPaise, int qtyMilli) {
  if (qtyMilli <= 0) return 0;
  return (totalPaise * 1000 / qtyMilli).round();
}

/// G8: purchase 20 pieces at 100 plus 200 extra -> landed cost 110 each.
int landedUnitCostPaise({
  required int qtyMilli,
  required int itemCostPaise,
  required int extraPaise,
}) {
  if (qtyMilli <= 0) return itemCostPaise;
  return ((itemCostPaise * qtyMilli / 1000).round() + extraPaise) *
      1000 ~/
      qtyMilli;
}

/// Spread an extra cost over lines in proportion to their value. The last
/// line takes the remainder so the parts always add up to [extraPaise].
List<int> spreadExtraPaise(List<int> lineTotals, int extraPaise) {
  if (lineTotals.isEmpty) return const [];
  final total = lineTotals.fold<int>(0, (a, b) => a + b);
  if (extraPaise <= 0 || total <= 0) {
    return List<int>.filled(lineTotals.length, 0);
  }
  final result = <int>[];
  var given = 0;
  for (var i = 0; i < lineTotals.length; i++) {
    if (i == lineTotals.length - 1) {
      result.add(extraPaise - given);
    } else {
      final share = (extraPaise * lineTotals[i] / total).round();
      result.add(share);
      given += share;
    }
  }
  return result;
}

class CostLot {
  const CostLot({
    required this.qtyMilli,
    required this.unitCostPaise,
    this.ref = '',
  });
  final int qtyMilli;
  final int unitCostPaise;
  final String ref;
}

class CostSlice {
  const CostSlice({
    required this.qtyMilli,
    required this.unitCostPaise,
    this.ref = '',
  });
  final int qtyMilli;
  final int unitCostPaise;
  final String ref;

  int get costPaise => lineTotalPaise(unitCostPaise, qtyMilli);
}

class FifoAllocation {
  const FifoAllocation(this.slices);
  final List<CostSlice> slices;

  int get qtyMilli => slices.fold<int>(0, (sum, s) => sum + s.qtyMilli);
  int get costPaise => slices.fold<int>(0, (sum, s) => sum + s.costPaise);
  int get unitCostPaise => perUnitPaise(costPaise, qtyMilli);
}

/// Takes [qtyMilli] from the oldest lots first. Returns null when there is not
/// enough stock. Never returns a partial allocation.
FifoAllocation? allocateFifo(List<CostLot> lots, int qtyMilli) {
  if (qtyMilli <= 0) return const FifoAllocation([]);
  var left = qtyMilli;
  final slices = <CostSlice>[];
  for (final lot in lots) {
    if (left <= 0) break;
    if (lot.qtyMilli <= 0) continue;
    final take = lot.qtyMilli < left ? lot.qtyMilli : left;
    slices.add(
      CostSlice(
        qtyMilli: take,
        unitCostPaise: lot.unitCostPaise,
        ref: lot.ref,
      ),
    );
    left -= take;
  }
  if (left > 0) return null;
  return FifoAllocation(slices);
}

/// Reverse-FIFO return. The newest slices go back first, matching the rule
/// "good items go back to the same batches in reverse allocation order".
/// Damaged pieces consume the slice but put no stock or cost back.
class ReturnTake {
  const ReturnTake({required this.costPaise, required this.slices});
  final int costPaise;
  final List<CostSlice> slices;
}

ReturnTake takeBackFromSlices(
  List<CostSlice> slices,
  int qtyMilli, {
  required bool good,
}) {
  var left = qtyMilli;
  var cost = 0;
  final taken = <CostSlice>[];
  for (final slice in slices.reversed) {
    if (left <= 0) break;
    if (slice.qtyMilli <= 0) continue;
    final take = slice.qtyMilli < left ? slice.qtyMilli : left;
    taken.add(
      CostSlice(
        qtyMilli: take,
        unitCostPaise: slice.unitCostPaise,
        ref: slice.ref,
      ),
    );
    if (good) cost += lineTotalPaise(slice.unitCostPaise, take);
    left -= take;
  }
  return ReturnTake(
    costPaise: left > 0 ? 0 : cost,
    slices: left > 0 ? const [] : taken,
  );
}

/// G6: pieces shown as available in a new bill.
int availableForSale(int stockMilli, int reservedMilli) {
  final v = stockMilli - reservedMilli;
  return v < 0 ? 0 : v;
}

/// G5: loss is positive when the selling price is below the bought price.
int lossPerUnitPaise(int costPaise, int pricePaise) =>
    pricePaise < costPaise ? costPaise - pricePaise : 0;

int owedPaise({required int totalPaise, required int paidPaise}) {
  final owed = totalPaise - paidPaise;
  return owed < 0 ? 0 : owed;
}

int changePaise({required int givenPaise, required int totalPaise}) {
  final change = givenPaise - totalPaise;
  return change < 0 ? 0 : change;
}

/// Round a cash amount up to the next friendly note, used by the cash chips.
int nextCashStep(int totalPaise, int stepPaise) {
  if (stepPaise <= 0) return totalPaise;
  final steps = (totalPaise / stepPaise).ceil();
  return steps * stepPaise;
}
