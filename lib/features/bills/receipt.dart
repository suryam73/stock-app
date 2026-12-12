import 'package:share_plus/share_plus.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../data/db/database.dart';
import '../../data/models.dart';

class ReceiptLine {
  const ReceiptLine({
    required this.name,
    required this.qtyMilli,
    required this.unit,
    required this.pricePaise,
    required this.linePaise,
  });
  final String name;
  final int qtyMilli;
  final String unit;
  final int pricePaise;
  final int linePaise;
}

String buildReceipt({
  required L l,
  required String shopName,
  required BillRow bill,
  required List<ReceiptLine> lines,
  required int paidPaise,
  required int duePaise,
  String? partyName,
  int? changePaise,
}) {
  final sb = StringBuffer();
  if (shopName.trim().isNotEmpty) sb.writeln(shopName.trim());
  sb.writeln(
    '${bill.kind == 'sale' ? (l.ta ? 'பில்' : 'Bill') : (l.ta ? 'திருப்பம்' : 'Return')} ${bill.billNo}',
  );
  sb.writeln(formatDateTime(bill.billDate));
  if (partyName != null && partyName.trim().isNotEmpty) {
    sb.writeln('${l.customer}: ${partyName.trim()}');
  }
  sb.writeln('--------------------------------');
  for (final it in lines) {
    sb.writeln(it.name);
    sb.writeln(
      '  ${formatQty(it.qtyMilli, it.unit)} × ${formatMoney(it.pricePaise)} = ${formatMoney(it.linePaise)}',
    );
  }
  sb.writeln('--------------------------------');
  sb.writeln('${l.subtotal}: ${formatMoney(bill.subtotalPaise)}');
  if (bill.discountPaise > 0) {
    sb.writeln('${l.discount}: −${formatMoney(bill.discountPaise)}');
  }
  sb.writeln('${l.total}: ${formatMoney(bill.totalPaise)}');
  sb.writeln('${l.paid}: ${formatMoney(paidPaise)}');
  if (duePaise > 0) {
    sb.writeln('${l.balance}: ${formatMoney(duePaise)}');
  }
  if (changePaise != null && changePaise > 0) {
    sb.writeln('${l.change}: ${formatMoney(changePaise)}');
  }
  sb.writeln();
  sb.writeln(l.ta ? 'நன்றி! மீண்டும் வாருங்கள்.' : 'Thank you. Please visit again.');
  return sb.toString();
}

String buildReceiptText({
  required L l,
  required String shopName,
  required BillWithMeta bill,
  required List<BillItemRow> items,
  int? changePaise,
}) {
  return buildReceipt(
    l: l,
    shopName: shopName,
    bill: bill.bill,
    lines: [
      for (final it in items)
        ReceiptLine(
          name: it.nameSnapshot,
          qtyMilli: it.qtyMilli,
          unit: it.unit,
          pricePaise: it.unitPricePaise,
          linePaise: it.linePaise,
        ),
    ],
    paidPaise: bill.paidPaise,
    duePaise: bill.duePaise,
    partyName: bill.partyName,
    changePaise: changePaise,
  );
}

Future<void> shareReceiptText(String text) async {
  await SharePlus.instance.share(
    ShareParams(text: text, subject: 'ClothStock bill'),
  );
}
