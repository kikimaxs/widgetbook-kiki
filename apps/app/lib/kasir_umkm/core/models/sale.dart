import 'package:freezed_annotation/freezed_annotation.dart';

import '../money/discount.dart';
import '../money/pricing.dart' show PaymentMethod, Totals;

part 'sale.freezed.dart';
part 'sale.g.dart';

@freezed
abstract class SaleItem with _$SaleItem {
  const factory SaleItem({
    required String productId,
    required int priceVersion,
    required String productName,
    required int unitPrice,
    required int quantity,
    Discount? discount,
    required int lineGross,
    required int discountAmount,
    required int lineTotal,
  }) = _SaleItem;

  factory SaleItem.fromJson(Map<String, dynamic> json) => _$SaleItemFromJson(json);
}

@freezed
abstract class Payment with _$Payment {
  const factory Payment({
    required PaymentMethod method,
    required int amountPaid,
    required int changeAmount,
    @JsonKey(includeIfNull: false) String? reference,
    @JsonKey(includeIfNull: false) bool? fundsConfirmed,
  }) = _Payment;

  factory Payment.fromJson(Map<String, dynamic> json) => _$PaymentFromJson(json);
}

@freezed
abstract class SaleInput with _$SaleInput {
  const factory SaleInput({
    required String id,
    @Default(1) int payloadVersion,
    required String receiptNumber,
    required String cashierId,
    required DateTime soldAt,
    required String dataEpoch,
    required int settingsVersion,
    @Default(false) bool createdOffline,
    required List<SaleItem> items,
    Discount? orderDiscount,
    required bool taxEnabled,
    required int taxRateBp,
    required Totals totals,
    required Payment payment,
  }) = _SaleInput;

  factory SaleInput.fromJson(Map<String, dynamic> json) => _$SaleInputFromJson(json);
}

@freezed
abstract class VoidInfo with _$VoidInfo {
  const factory VoidInfo({
    required DateTime voidedAt,
    required String voidedByName,
    required String reason,
  }) = _VoidInfo;

  factory VoidInfo.fromJson(Map<String, dynamic> json) => _$VoidInfoFromJson(json);
}

@freezed
abstract class Sale with _$Sale {
  const factory Sale({
    required String id,
    required String receiptNumber,
    required String cashierId,
    required DateTime soldAt,
    @Default(false) bool createdOffline,
    required List<SaleItem> items,
    Discount? orderDiscount,
    required bool taxEnabled,
    required int taxRateBp,
    required Totals totals,
    required Payment payment,
    required String status,
    required String businessDate,
    required String storeName,
    required String cashierName,
    @Default(<String>[]) List<String> reviewFlags,
    VoidInfo? voidInfo,
  }) = _Sale;

  factory Sale.fromJson(Map<String, dynamic> json) => _$SaleFromJson(json);
}
