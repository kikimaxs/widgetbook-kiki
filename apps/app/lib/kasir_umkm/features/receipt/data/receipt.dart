import '../../../core/barcode/barcode_rules.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/sale.dart';
import '../../../core/models/store.dart';
import '../../../core/money/money.dart';
import '../../../core/money/pricing.dart';
import '../../../core/time/clock.dart';

const receiptColumns = 32;

class ReceiptItem {
  const ReceiptItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
    required this.discountAmount,
  });
  final String name;
  final int quantity;
  final int unitPrice;
  final int lineTotal;
  final int discountAmount;
}

class ReceiptData {
  const ReceiptData({
    required this.storeName,
    this.address,
    this.phone,
    this.footer,
    required this.receiptNumber,
    required this.soldAt,
    required this.timezone,
    required this.cashierName,
    required this.items,
    required this.subtotal,
    required this.discountTotal,
    required this.taxEnabled,
    required this.taxRateBp,
    required this.taxAmount,
    required this.grandTotal,
    required this.method,
    required this.amountPaid,
    required this.changeAmount,
    this.voided = false,
    this.isCopy = false,
  });

  final String storeName;
  final String? address;
  final String? phone;
  final String? footer;
  final String receiptNumber;
  final DateTime soldAt;
  final String timezone;
  final String cashierName;
  final List<ReceiptItem> items;
  final int subtotal;
  final int discountTotal;
  final bool taxEnabled;
  final int taxRateBp;
  final int taxAmount;
  final int grandTotal;
  final PaymentMethod method;
  final int amountPaid;
  final int changeAmount;
  final bool voided;

  final bool isCopy;

  ReceiptData asCopy() => ReceiptData(
        storeName: storeName,
        address: address,
        phone: phone,
        footer: footer,
        receiptNumber: receiptNumber,
        soldAt: soldAt,
        timezone: timezone,
        cashierName: cashierName,
        items: items,
        subtotal: subtotal,
        discountTotal: discountTotal,
        taxEnabled: taxEnabled,
        taxRateBp: taxRateBp,
        taxAmount: taxAmount,
        grandTotal: grandTotal,
        method: method,
        amountPaid: amountPaid,
        changeAmount: changeAmount,
        voided: voided,
        isCopy: true,
      );

  factory ReceiptData.fromInput(SaleInput sale, Store store, String cashierName) => ReceiptData(
        storeName: store.name,
        address: store.address,
        phone: store.phone,
        footer: store.receiptFooter,
        receiptNumber: sale.receiptNumber,
        soldAt: sale.soldAt,
        timezone: store.timezone,
        cashierName: cashierName,
        items: _items(sale.items),
        subtotal: sale.totals.subtotal,
        discountTotal: sale.totals.discountTotal,
        taxEnabled: sale.taxEnabled,
        taxRateBp: sale.taxRateBp,
        taxAmount: sale.totals.taxAmount,
        grandTotal: sale.totals.grandTotal,
        method: sale.payment.method,
        amountPaid: sale.payment.amountPaid,
        changeAmount: sale.payment.changeAmount,
      );

  factory ReceiptData.fromSale(Sale sale, {Store? store}) => ReceiptData(
        storeName: sale.storeName,
        address: store?.address,
        phone: store?.phone,
        footer: store?.receiptFooter,
        receiptNumber: sale.receiptNumber,
        soldAt: sale.soldAt,
        timezone: store?.timezone ?? defaultTimezone,
        cashierName: sale.cashierName,
        items: _items(sale.items),
        subtotal: sale.totals.subtotal,
        discountTotal: sale.totals.discountTotal,
        taxEnabled: sale.taxEnabled,
        taxRateBp: sale.taxRateBp,
        taxAmount: sale.totals.taxAmount,
        grandTotal: sale.totals.grandTotal,
        method: sale.payment.method,
        amountPaid: sale.payment.amountPaid,
        changeAmount: sale.payment.changeAmount,
        voided: sale.status == 'voided',
      );

  static List<ReceiptItem> _items(List<SaleItem> items) => [
        for (final i in items)
          ReceiptItem(
            name: i.productName,
            quantity: i.quantity,
            unitPrice: i.unitPrice,
            lineTotal: i.lineTotal,
            discountAmount: i.discountAmount,
          ),
      ];
}

class ReceiptLabels {
  ReceiptLabels();
  String get cashier => S.t('receipt.cashier');
  String get itemDiscount => S.t('receipt.itemDiscount');
  String get subtotal => S.t('receipt.subtotal');
  String get discount => S.t('receipt.discount');
  String tax(String rate) => S.t('pos.tax.label', {'rate': rate});
  String get total => S.t('receipt.total');
  String method(PaymentMethod m) => switch (m) {
        PaymentMethod.cash => S.t('pay.methodCash'),
        PaymentMethod.transfer => S.t('pay.methodTransfer'),
        PaymentMethod.qris => S.t('pay.methodQris'),
      };
  String get change => S.t('pay.change');
  String get thanks => S.t('receipt.thanks');
  String get copy => S.t('receipt.copyLabel');
  String get voided => S.t('receipt.voidLabel');
}

sealed class ReceiptBlock {
  const ReceiptBlock();
}

class TextBlock extends ReceiptBlock {
  const TextBlock(this.lines);
  final List<String> lines;
}

class BarcodeBlock extends ReceiptBlock {
  const BarcodeBlock(this.value, this.caption);
  final String value;
  final String caption;
}

String sanitizeForPrinter(String text) {
  const map = {'é': 'e', 'è': 'e', 'ê': 'e', 'á': 'a', 'à': 'a', 'â': 'a', 'ó': 'o', 'ò': 'o', 'ô': 'o', 'í': 'i', 'ì': 'i', 'ú': 'u', 'ù': 'u', 'ñ': 'n', 'ç': 'c', '“': '"', '”': '"', '‘': "'", '’': "'", '–': '-', '—': '-', '·': '-', '•': '*'};
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    final ch = String.fromCharCode(rune);
    if (rune >= 0x20 && rune <= 0x7E) {
      buffer.write(ch);
    } else {
      buffer.write(map[ch.toLowerCase()] ?? '?');
    }
  }
  return buffer.toString();
}

List<String> wrapText(String text, [int width = receiptColumns]) {
  final words = text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  final lines = <String>[];
  var current = '';
  for (var word in words) {
    while (word.length > width) {
      if (current.isNotEmpty) {
        lines.add(current);
        current = '';
      }
      lines.add(word.substring(0, width));
      word = word.substring(width);
    }
    if (current.isEmpty) {
      current = word;
    } else if (current.length + 1 + word.length <= width) {
      current += ' $word';
    } else {
      lines.add(current);
      current = word;
    }
  }
  if (current.isNotEmpty) lines.add(current);
  return lines;
}

String center(String text, [int width = receiptColumns]) {
  final clipped = text.length > width ? text.substring(0, width) : text;
  return '${' ' * ((width - clipped.length) ~/ 2)}$clipped';
}

String row(String left, String right, [int width = receiptColumns]) {
  final room = width - right.length - 1;
  final l = left.length > room ? left.substring(0, room < 0 ? 0 : room) : left;
  final gap = width - l.length - right.length;
  return '$l${' ' * (gap < 1 ? 1 : gap)}$right';
}

final _rule = '-' * receiptColumns;

List<ReceiptBlock> buildReceiptBlocks(ReceiptData data, ReceiptLabels labels) {
  final head = <String>[];
  for (final line in wrapText(sanitizeForPrinter(data.storeName).toUpperCase())) {
    head.add(center(line));
  }
  if (data.address != null && data.address!.trim().isNotEmpty) {
    for (final line in wrapText(sanitizeForPrinter(data.address!))) {
      head.add(center(line));
    }
  }
  if (data.phone != null && data.phone!.trim().isNotEmpty) head.add(center(sanitizeForPrinter(data.phone!)));
  if (data.voided) {
    head.add(center(labels.voided));
  } else if (data.isCopy) {
    head.add(center(labels.copy));
  }
  head.add(_rule);

  final meta = <String>[];
  final when = formatDateTime(data.soldAt, data.timezone);
  final cashier = '${labels.cashier}: ${sanitizeForPrinter(data.cashierName)}';
  if (when.length + 2 + cashier.length <= receiptColumns) {
    meta.add(row(when, cashier));
  } else {
    meta.add(when);
    meta.addAll(wrapText(cashier));
  }
  meta.add(_rule);

  final items = <String>[];
  for (final item in data.items) {
    items.addAll(wrapText(sanitizeForPrinter(item.name)));
    items.add(row('  ${item.quantity} x ${formatNumber(item.unitPrice)}', formatNumber(item.lineTotal + item.discountAmount)));
    if (item.discountAmount > 0) {
      items.add(row('  ${labels.itemDiscount}', '-${formatNumber(item.discountAmount)}'));
    }
  }
  items.add(_rule);

  final totals = <String>[row(labels.subtotal, formatNumber(data.subtotal))];
  if (data.discountTotal > 0) totals.add(row(labels.discount, '-${formatNumber(data.discountTotal)}'));
  if (data.taxEnabled) totals.add(row(labels.tax(bpToPercentText(data.taxRateBp)), formatNumber(data.taxAmount)));
  totals.add(row(labels.total.toUpperCase(), formatNumber(data.grandTotal)));
  totals.add(row(labels.method(data.method), formatNumber(data.amountPaid)));
  if (data.method == PaymentMethod.cash) totals.add(row(labels.change, formatNumber(data.changeAmount)));
  totals.add(_rule);

  final footText = (data.footer ?? '').trim().isEmpty ? labels.thanks : data.footer!;
  final foot = [for (final l in wrapText(sanitizeForPrinter(footText))) center(l)];

  return [
    TextBlock(head),
    BarcodeBlock(data.receiptNumber, center(formatReceiptNumber(data.receiptNumber))),
    TextBlock([...meta, ...items, ...totals, ...foot]),
  ];
}

String receiptAsText(List<ReceiptBlock> blocks) =>
    blocks.map((b) => b is TextBlock ? b.lines.join('\n') : (b as BarcodeBlock).caption).join('\n');
