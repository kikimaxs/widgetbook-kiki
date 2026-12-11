// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SaleItem _$SaleItemFromJson(Map<String, dynamic> json) => _SaleItem(
  productId: json['productId'] as String,
  priceVersion: (json['priceVersion'] as num).toInt(),
  productName: json['productName'] as String,
  unitPrice: (json['unitPrice'] as num).toInt(),
  quantity: (json['quantity'] as num).toInt(),
  discount: json['discount'] == null
      ? null
      : Discount.fromJson(json['discount'] as Map<String, dynamic>),
  lineGross: (json['lineGross'] as num).toInt(),
  discountAmount: (json['discountAmount'] as num).toInt(),
  lineTotal: (json['lineTotal'] as num).toInt(),
);

Map<String, dynamic> _$SaleItemToJson(_SaleItem instance) => <String, dynamic>{
  'productId': instance.productId,
  'priceVersion': instance.priceVersion,
  'productName': instance.productName,
  'unitPrice': instance.unitPrice,
  'quantity': instance.quantity,
  'discount': instance.discount?.toJson(),
  'lineGross': instance.lineGross,
  'discountAmount': instance.discountAmount,
  'lineTotal': instance.lineTotal,
};

_Payment _$PaymentFromJson(Map<String, dynamic> json) => _Payment(
  method: $enumDecode(_$PaymentMethodEnumMap, json['method']),
  amountPaid: (json['amountPaid'] as num).toInt(),
  changeAmount: (json['changeAmount'] as num).toInt(),
  reference: json['reference'] as String?,
  fundsConfirmed: json['fundsConfirmed'] as bool?,
);

Map<String, dynamic> _$PaymentToJson(_Payment instance) => <String, dynamic>{
  'method': _$PaymentMethodEnumMap[instance.method]!,
  'amountPaid': instance.amountPaid,
  'changeAmount': instance.changeAmount,
  'reference': ?instance.reference,
  'fundsConfirmed': ?instance.fundsConfirmed,
};

const _$PaymentMethodEnumMap = {
  PaymentMethod.cash: 'cash',
  PaymentMethod.transfer: 'transfer',
  PaymentMethod.qris: 'qris',
};

_SaleInput _$SaleInputFromJson(Map<String, dynamic> json) => _SaleInput(
  id: json['id'] as String,
  payloadVersion: (json['payloadVersion'] as num?)?.toInt() ?? 1,
  receiptNumber: json['receiptNumber'] as String,
  cashierId: json['cashierId'] as String,
  soldAt: DateTime.parse(json['soldAt'] as String),
  dataEpoch: json['dataEpoch'] as String,
  settingsVersion: (json['settingsVersion'] as num).toInt(),
  createdOffline: json['createdOffline'] as bool? ?? false,
  items: (json['items'] as List<dynamic>)
      .map((e) => SaleItem.fromJson(e as Map<String, dynamic>))
      .toList(),
  orderDiscount: json['orderDiscount'] == null
      ? null
      : Discount.fromJson(json['orderDiscount'] as Map<String, dynamic>),
  taxEnabled: json['taxEnabled'] as bool,
  taxRateBp: (json['taxRateBp'] as num).toInt(),
  totals: Totals.fromJson(json['totals'] as Map<String, dynamic>),
  payment: Payment.fromJson(json['payment'] as Map<String, dynamic>),
);

Map<String, dynamic> _$SaleInputToJson(_SaleInput instance) =>
    <String, dynamic>{
      'id': instance.id,
      'payloadVersion': instance.payloadVersion,
      'receiptNumber': instance.receiptNumber,
      'cashierId': instance.cashierId,
      'soldAt': instance.soldAt.toIso8601String(),
      'dataEpoch': instance.dataEpoch,
      'settingsVersion': instance.settingsVersion,
      'createdOffline': instance.createdOffline,
      'items': instance.items.map((e) => e.toJson()).toList(),
      'orderDiscount': instance.orderDiscount?.toJson(),
      'taxEnabled': instance.taxEnabled,
      'taxRateBp': instance.taxRateBp,
      'totals': instance.totals.toJson(),
      'payment': instance.payment.toJson(),
    };

_VoidInfo _$VoidInfoFromJson(Map<String, dynamic> json) => _VoidInfo(
  voidedAt: DateTime.parse(json['voidedAt'] as String),
  voidedByName: json['voidedByName'] as String,
  reason: json['reason'] as String,
);

Map<String, dynamic> _$VoidInfoToJson(_VoidInfo instance) => <String, dynamic>{
  'voidedAt': instance.voidedAt.toIso8601String(),
  'voidedByName': instance.voidedByName,
  'reason': instance.reason,
};

_Sale _$SaleFromJson(Map<String, dynamic> json) => _Sale(
  id: json['id'] as String,
  receiptNumber: json['receiptNumber'] as String,
  cashierId: json['cashierId'] as String,
  soldAt: DateTime.parse(json['soldAt'] as String),
  createdOffline: json['createdOffline'] as bool? ?? false,
  items: (json['items'] as List<dynamic>)
      .map((e) => SaleItem.fromJson(e as Map<String, dynamic>))
      .toList(),
  orderDiscount: json['orderDiscount'] == null
      ? null
      : Discount.fromJson(json['orderDiscount'] as Map<String, dynamic>),
  taxEnabled: json['taxEnabled'] as bool,
  taxRateBp: (json['taxRateBp'] as num).toInt(),
  totals: Totals.fromJson(json['totals'] as Map<String, dynamic>),
  payment: Payment.fromJson(json['payment'] as Map<String, dynamic>),
  status: json['status'] as String,
  businessDate: json['businessDate'] as String,
  storeName: json['storeName'] as String,
  cashierName: json['cashierName'] as String,
  reviewFlags:
      (json['reviewFlags'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  voidInfo: json['voidInfo'] == null
      ? null
      : VoidInfo.fromJson(json['voidInfo'] as Map<String, dynamic>),
);

Map<String, dynamic> _$SaleToJson(_Sale instance) => <String, dynamic>{
  'id': instance.id,
  'receiptNumber': instance.receiptNumber,
  'cashierId': instance.cashierId,
  'soldAt': instance.soldAt.toIso8601String(),
  'createdOffline': instance.createdOffline,
  'items': instance.items.map((e) => e.toJson()).toList(),
  'orderDiscount': instance.orderDiscount?.toJson(),
  'taxEnabled': instance.taxEnabled,
  'taxRateBp': instance.taxRateBp,
  'totals': instance.totals.toJson(),
  'payment': instance.payment.toJson(),
  'status': instance.status,
  'businessDate': instance.businessDate,
  'storeName': instance.storeName,
  'cashierName': instance.cashierName,
  'reviewFlags': instance.reviewFlags,
  'voidInfo': instance.voidInfo?.toJson(),
};
