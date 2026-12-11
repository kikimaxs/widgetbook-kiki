import 'discount.dart';

enum PaymentMethod { cash, transfer, qris }

enum Role { owner, cashier }

enum PricingErrorCode { validationError, discountExceedsValue, discountNotAllowed, paymentInvalid }

class PricingLimits {
  static const maxPrice = 1000000000;
  static const maxQuantity = 10000;
  static const maxLines = 100;
  static const maxSubtotal = 100000000000;
}

class PricingItem {
  const PricingItem({
    required this.unitPrice,
    required this.quantity,
    required this.discount,
    this.productDiscount,
  });

  final int unitPrice;
  final int quantity;

  final Discount? discount;

  final Discount? productDiscount;
}

class LineResult {
  const LineResult(this.lineGross, this.discountAmount, this.lineTotal);
  final int lineGross;
  final int discountAmount;
  final int lineTotal;

  @override
  bool operator ==(Object other) =>
      other is LineResult &&
      other.lineGross == lineGross &&
      other.discountAmount == discountAmount &&
      other.lineTotal == lineTotal;

  @override
  int get hashCode => Object.hash(lineGross, discountAmount, lineTotal);

  @override
  String toString() => 'LineResult($lineGross, $discountAmount, $lineTotal)';
}

class Totals {
  const Totals({
    required this.subtotal,
    required this.itemDiscountTotal,
    required this.orderDiscountAmount,
    required this.discountTotal,
    required this.taxableAmount,
    required this.taxAmount,
    required this.grandTotal,
  });

  final int subtotal;
  final int itemDiscountTotal;
  final int orderDiscountAmount;
  final int discountTotal;
  final int taxableAmount;
  final int taxAmount;
  final int grandTotal;

  Map<String, dynamic> toJson() => {
        'subtotal': subtotal,
        'itemDiscountTotal': itemDiscountTotal,
        'orderDiscountAmount': orderDiscountAmount,
        'discountTotal': discountTotal,
        'taxableAmount': taxableAmount,
        'taxAmount': taxAmount,
        'grandTotal': grandTotal,
      };

  factory Totals.fromJson(Map<String, dynamic> j) => Totals(
        subtotal: (j['subtotal'] as num).toInt(),
        itemDiscountTotal: (j['itemDiscountTotal'] as num).toInt(),
        orderDiscountAmount: (j['orderDiscountAmount'] as num).toInt(),
        discountTotal: (j['discountTotal'] as num).toInt(),
        taxableAmount: (j['taxableAmount'] as num).toInt(),
        taxAmount: (j['taxAmount'] as num).toInt(),
        grandTotal: (j['grandTotal'] as num).toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is Totals &&
      other.subtotal == subtotal &&
      other.itemDiscountTotal == itemDiscountTotal &&
      other.orderDiscountAmount == orderDiscountAmount &&
      other.discountTotal == discountTotal &&
      other.taxableAmount == taxableAmount &&
      other.taxAmount == taxAmount &&
      other.grandTotal == grandTotal;

  @override
  int get hashCode => Object.hash(subtotal, itemDiscountTotal, orderDiscountAmount, discountTotal, taxableAmount, taxAmount, grandTotal);

  @override
  String toString() => 'Totals(${toJson()})';
}

sealed class PricingResult {
  const PricingResult();
}

class PricingOk extends PricingResult {
  const PricingOk({required this.items, required this.totals, required this.changeAmount});
  final List<LineResult> items;
  final Totals totals;
  final int? changeAmount;
}

class PricingFailure extends PricingResult {
  const PricingFailure(this.error, {this.itemIndex});
  final PricingErrorCode error;
  final int? itemIndex;
}

int? _discountOf(Discount? discount, int base) {
  if (discount == null) return 0;
  if (discount.value < 1) return null;
  if (discount.type == DiscountType.percent) {
    if (discount.value > 10000) return null;
    return (base * discount.value) ~/ 10000;
  }
  return discount.value <= base ? discount.value : null;
}

Discount? productDiscountToLine(Discount? discount, int quantity) {
  if (discount == null) return null;
  return discount.type == DiscountType.amount ? Discount(DiscountType.amount, discount.value * quantity) : discount;
}

PricingResult calculatePricing({
  required Role role,
  required bool taxEnabled,
  required int taxRateBp,
  required List<PricingItem> items,
  required Discount? orderDiscount,
  PaymentMethod? paymentMethod,
  int? amountPaid,
}) {
  if (items.isEmpty || items.length > PricingLimits.maxLines) return const PricingFailure(PricingErrorCode.validationError);
  if (taxRateBp < 0 || taxRateBp > 10000) return const PricingFailure(PricingErrorCode.validationError);

  final lines = <LineResult>[];
  var subtotal = 0;
  var itemDiscountTotal = 0;
  for (var index = 0; index < items.length; index++) {
    final item = items[index];
    if (item.unitPrice < 0 || item.unitPrice > PricingLimits.maxPrice) {
      return PricingFailure(PricingErrorCode.validationError, itemIndex: index);
    }
    if (item.quantity < 1 || item.quantity > PricingLimits.maxQuantity) {
      return PricingFailure(PricingErrorCode.validationError, itemIndex: index);
    }
    final lineGross = item.unitPrice * item.quantity;
    final discountAmount = _discountOf(item.discount, lineGross);
    if (discountAmount == null) return PricingFailure(PricingErrorCode.discountExceedsValue, itemIndex: index);
    lines.add(LineResult(lineGross, discountAmount, lineGross - discountAmount));
    subtotal += lineGross;
    itemDiscountTotal += discountAmount;
  }
  if (subtotal > PricingLimits.maxSubtotal) return const PricingFailure(PricingErrorCode.validationError);
  final net = subtotal - itemDiscountTotal;
  final orderDiscountAmount = _discountOf(orderDiscount, net);
  if (orderDiscountAmount == null) return const PricingFailure(PricingErrorCode.discountExceedsValue);

  if (role == Role.cashier) {
    if (orderDiscount != null) return const PricingFailure(PricingErrorCode.discountNotAllowed);
    for (var index = 0; index < items.length; index++) {
      final expected = productDiscountToLine(items[index].productDiscount, items[index].quantity);
      if (items[index].discount != expected) {
        return PricingFailure(PricingErrorCode.discountNotAllowed, itemIndex: index);
      }
    }
  }

  final discountTotal = itemDiscountTotal + orderDiscountAmount;
  final taxableAmount = subtotal - discountTotal;
  final taxAmount = taxEnabled ? (taxableAmount * taxRateBp + 5000) ~/ 10000 : 0;
  final grandTotal = taxableAmount + taxAmount;
  final totals = Totals(
    subtotal: subtotal,
    itemDiscountTotal: itemDiscountTotal,
    orderDiscountAmount: orderDiscountAmount,
    discountTotal: discountTotal,
    taxableAmount: taxableAmount,
    taxAmount: taxAmount,
    grandTotal: grandTotal,
  );

  int? change;
  if (paymentMethod != null && amountPaid != null) {
    if (amountPaid < 0) return const PricingFailure(PricingErrorCode.paymentInvalid);
    if (paymentMethod == PaymentMethod.cash) {
      if (amountPaid < grandTotal) return const PricingFailure(PricingErrorCode.paymentInvalid);
      change = amountPaid - grandTotal;
    } else {
      if (amountPaid != grandTotal) return const PricingFailure(PricingErrorCode.paymentInvalid);
      change = 0;
    }
  }
  return PricingOk(items: lines, totals: totals, changeAmount: change);
}

int effectiveUnitPrice(int price, Discount? discount) {
  if (discount == null) return price;
  if (discount.type == DiscountType.amount) return price - discount.value < 0 ? 0 : price - discount.value;
  return price - (price * discount.value) ~/ 10000;
}
