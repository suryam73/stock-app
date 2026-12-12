import '../domain/costing.dart';
import 'db/database.dart';

class ProductStock {
  const ProductStock({required this.product, required this.stockMilli});
  final ProductRow product;
  final int stockMilli;

  bool get isOut => stockMilli <= 0;
  bool get isLow =>
      !isOut && product.lowStockMilli > 0 && stockMilli <= product.lowStockMilli;
  bool get isHealthy => !isOut && !isLow;
}

class BillWithMeta {
  const BillWithMeta({
    required this.bill,
    required this.paidPaise,
    required this.itemCount,
    this.partyName,
    this.partyPhone,
  });

  final BillRow bill;
  final int paidPaise;
  final int itemCount;
  final String? partyName;
  final String? partyPhone;

  bool get isSale => bill.kind == 'sale';
  int get settledPaise => paidPaise.clamp(0, bill.totalPaise);
  int get duePaise => (bill.totalPaise - settledPaise).clamp(0, bill.totalPaise);
  bool get isFullySettled => duePaise <= 0;
  bool get isPartPaid => paidPaise > 0 && !isFullySettled;

  String get displayParty => (partyName == null || partyName!.trim().isEmpty)
      ? ''
      : partyName!.trim();
}

class PartyBalance {
  const PartyBalance({
    required this.party,
    required this.balancePaise,
    required this.billCount,
  });

  final PartyRow party;
  final int balancePaise;
  final int billCount;

  bool get isCustomer => party.kind == 'customer';
  bool get hasDue => balancePaise > 0;
  bool get hasAdvance => balancePaise < 0;
}

class BillItemLine {
  const BillItemLine({
    required this.item,
    required this.returnedMilli,
  });
  final BillItemRow item;
  final int returnedMilli;

  int get returnableMilli => (item.qtyMilli - returnedMilli).clamp(0, item.qtyMilli);
  int get linePaise => item.linePaise;
}

class PurchaseWithMeta {
  const PurchaseWithMeta({
    required this.purchase,
    required this.paidPaise,
    required this.itemCount,
    this.supplierName,
  });
  final PurchaseRow purchase;
  final int paidPaise;
  final int itemCount;
  final String? supplierName;

  int get duePaise => (purchase.totalPaise - paidPaise).clamp(0, purchase.totalPaise);
}

class SalesSummary {
  const SalesSummary({
    this.salesPaise = 0,
    this.returnsPaise = 0,
    this.saleCount = 0,
    this.returnCount = 0,
    this.itemsSoldMilli = 0,
    this.itemsReturnedMilli = 0,
    this.costSoldPaise = 0,
    this.costReturnedPaise = 0,
    this.settledPaise = 0,
    this.cashPaise = 0,
    this.upiPaise = 0,
    this.cardPaise = 0,
    this.creditPaise = 0,
    this.expensesPaise = 0,
  });

  final int salesPaise;
  final int returnsPaise;
  final int saleCount;
  final int returnCount;
  final int itemsSoldMilli;
  final int itemsReturnedMilli;
  final int costSoldPaise;
  final int costReturnedPaise;
  final int settledPaise;
  final int cashPaise;
  final int upiPaise;
  final int cardPaise;
  final int creditPaise;
  final int expensesPaise;

  int get netSalesPaise => salesPaise - returnsPaise;
  int get profitPaise => netSalesPaise - (costSoldPaise - costReturnedPaise);
  int get netProfitPaise => profitPaise - expensesPaise;
  int get billCount => saleCount;
  int get netItemsMilli => itemsSoldMilli - itemsReturnedMilli;
}

class TopProduct {
  const TopProduct({
    required this.name,
    required this.qtyMilli,
    required this.revenuePaise,
    this.unit = 'm',
  });
  final String name;
  final int qtyMilli;
  final int revenuePaise;
  final String unit;
}

class StockSummary {
  const StockSummary({
    this.totalProducts = 0,
    this.lowStockCount = 0,
    this.outOfStockCount = 0,
    this.stockValuePaise = 0,
    this.totalQtyMilli = 0,
  });

  final int totalProducts;
  final int lowStockCount;
  final int outOfStockCount;
  final int stockValuePaise;
  final int totalQtyMilli;
}

class ProductDraft {
  const ProductDraft({
    this.id,
    required this.name,
    required this.code,
    required this.category,
    required this.colorName,
    required this.unit,
    required this.purchasePaise,
    required this.salePaise,
    required this.lowStockMilli,
    required this.notes,
    this.openingStockMilli = 0,
  });

  final String? id;
  final String name;
  final String code;
  final String category;
  final String colorName;
  final String unit;
  final int purchasePaise;
  final int salePaise;
  final int lowStockMilli;
  final String notes;
  final int openingStockMilli;
}

class SaleLine {
  const SaleLine({
    required this.productId,
    required this.name,
    required this.unit,
    required this.qtyMilli,
    required this.unitPricePaise,
    required this.costPaise,
  });
  final String productId;
  final String name;
  final String unit;
  final int qtyMilli;
  final int unitPricePaise;
  final int costPaise;

  int get linePaise => lineTotalPaise(unitPricePaise, qtyMilli);
}

class SaleDraft {
  const SaleDraft({
    this.partyId,
    required this.lines,
    required this.discountPaise,
    required this.paymentMode,
    required this.paidPaise,
    required this.notes,
    this.billDate,
  });
  final String? partyId;
  final List<SaleLine> lines;
  final int discountPaise;
  final String paymentMode;
  final int paidPaise;
  final String notes;
  final int? billDate;
}

class ReturnLine {
  const ReturnLine({
    required this.billItemId,
    required this.productId,
    required this.name,
    required this.unit,
    required this.qtyMilli,
    required this.unitPricePaise,
    required this.costPaise,
    this.condition = 'good',
  });
  final String billItemId;
  final String productId;
  final String name;
  final String unit;
  final int qtyMilli;
  final int unitPricePaise;
  final int costPaise;

  /// good | damaged
  final String condition;

  int get linePaise => lineTotalPaise(unitPricePaise, qtyMilli);
}

class ReturnDraft {
  const ReturnDraft({
    required this.originalBillId,
    this.partyId,
    required this.lines,
    required this.refundMode,
    required this.notes,
  });
  final String originalBillId;
  final String? partyId;
  final List<ReturnLine> lines;

  /// cash | upi | exchange | none
  final String refundMode;
  final String notes;
}

class PurchaseLine {
  const PurchaseLine({
    required this.productId,
    required this.name,
    required this.unit,
    required this.qtyMilli,
    required this.costPaise,
  });
  final String productId;
  final String name;
  final String unit;
  final int qtyMilli;
  final int costPaise;

  int get linePaise => lineTotalPaise(costPaise, qtyMilli);
}

class PurchaseDraft {
  const PurchaseDraft({
    this.supplierId,
    required this.lines,
    required this.purchaseDate,
    required this.notes,
    required this.paidNowPaise,
    required this.paymentMode,
    this.extraPaise = 0,
  });
  final String? supplierId;
  final List<PurchaseLine> lines;
  final int purchaseDate;
  final String notes;
  final int paidNowPaise;
  final String paymentMode;

  /// Loading, transport, commission. Goes into landed stock cost.
  final int extraPaise;
}

class ExpenseDraft {
  const ExpenseDraft({
    required this.category,
    required this.amountPaise,
    required this.spentAt,
    required this.notes,
  });
  final String category;
  final int amountPaise;
  final int spentAt;
  final String notes;
}

class PartyDraft {
  const PartyDraft({
    this.id,
    required this.kind,
    required this.name,
    required this.phone,
    required this.address,
    required this.notes,
  });
  final String? id;
  final String kind;
  final String name;
  final String phone;
  final String address;
  final String notes;
}
