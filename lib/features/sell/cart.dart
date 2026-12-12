class CartLine {
  CartLine({
    required this.productId,
    required this.name,
    required this.unit,
    required this.qtyMilli,
    required this.pricePaise,
    required this.costPaise,
    required this.stockMilli,
  });

  final String productId;
  final String name;
  final String unit;
  final int stockMilli;
  int qtyMilli;
  int pricePaise;

  /// Cost snapshot is intentionally kept while selling; the shop's buying
  /// price may change before the bill is saved.
  final int costPaise;

  int get linePaise => (pricePaise * qtyMilli / 1000).round();

  int get stepMilli => unit == 'm' ? 500 : 1000;

  CartLine copy() => CartLine(
    productId: productId,
    name: name,
    unit: unit,
    qtyMilli: qtyMilli,
    pricePaise: pricePaise,
    costPaise: costPaise,
    stockMilli: stockMilli,
  );
}
