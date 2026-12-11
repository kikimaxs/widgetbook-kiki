// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sale.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

mixin _$SaleItem {

 String get productId; int get priceVersion; String get productName; int get unitPrice; int get quantity; Discount? get discount; int get lineGross; int get discountAmount; int get lineTotal;
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SaleItemCopyWith<SaleItem> get copyWith => _$SaleItemCopyWithImpl<SaleItem>(this as SaleItem, _$identity);

  Map<String, dynamic> toJson();

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SaleItem&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.priceVersion, priceVersion) || other.priceVersion == priceVersion)&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.discount, discount) || other.discount == discount)&&(identical(other.lineGross, lineGross) || other.lineGross == lineGross)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.lineTotal, lineTotal) || other.lineTotal == lineTotal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,productId,priceVersion,productName,unitPrice,quantity,discount,lineGross,discountAmount,lineTotal);

@override
String toString() {
  return 'SaleItem(productId: $productId, priceVersion: $priceVersion, productName: $productName, unitPrice: $unitPrice, quantity: $quantity, discount: $discount, lineGross: $lineGross, discountAmount: $discountAmount, lineTotal: $lineTotal)';
}

}

abstract mixin class $SaleItemCopyWith<$Res>  {
  factory $SaleItemCopyWith(SaleItem value, $Res Function(SaleItem) _then) = _$SaleItemCopyWithImpl;
@useResult
$Res call({
 String productId, int priceVersion, String productName, int unitPrice, int quantity, Discount? discount, int lineGross, int discountAmount, int lineTotal
});

}
class _$SaleItemCopyWithImpl<$Res>
    implements $SaleItemCopyWith<$Res> {
  _$SaleItemCopyWithImpl(this._self, this._then);

  final SaleItem _self;
  final $Res Function(SaleItem) _then;

@pragma('vm:prefer-inline') @override $Res call({Object? productId = null,Object? priceVersion = null,Object? productName = null,Object? unitPrice = null,Object? quantity = null,Object? discount = freezed,Object? lineGross = null,Object? discountAmount = null,Object? lineTotal = null,}) {
  return _then(_self.copyWith(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,priceVersion: null == priceVersion ? _self.priceVersion : priceVersion // ignore: cast_nullable_to_non_nullable
as int,productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,discount: freezed == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as Discount?,lineGross: null == lineGross ? _self.lineGross : lineGross // ignore: cast_nullable_to_non_nullable
as int,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as int,lineTotal: null == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}

extension SaleItemPatterns on SaleItem {

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SaleItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SaleItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SaleItem value)  $default,){
final _that = this;
switch (_that) {
case _SaleItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SaleItem value)?  $default,){
final _that = this;
switch (_that) {
case _SaleItem() when $default != null:
return $default(_that);case _:
  return null;

}
}

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String productId,  int priceVersion,  String productName,  int unitPrice,  int quantity,  Discount? discount,  int lineGross,  int discountAmount,  int lineTotal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SaleItem() when $default != null:
return $default(_that.productId,_that.priceVersion,_that.productName,_that.unitPrice,_that.quantity,_that.discount,_that.lineGross,_that.discountAmount,_that.lineTotal);case _:
  return orElse();

}
}

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String productId,  int priceVersion,  String productName,  int unitPrice,  int quantity,  Discount? discount,  int lineGross,  int discountAmount,  int lineTotal)  $default,) {final _that = this;
switch (_that) {
case _SaleItem():
return $default(_that.productId,_that.priceVersion,_that.productName,_that.unitPrice,_that.quantity,_that.discount,_that.lineGross,_that.discountAmount,_that.lineTotal);case _:
  throw StateError('Unexpected subclass');

}
}

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String productId,  int priceVersion,  String productName,  int unitPrice,  int quantity,  Discount? discount,  int lineGross,  int discountAmount,  int lineTotal)?  $default,) {final _that = this;
switch (_that) {
case _SaleItem() when $default != null:
return $default(_that.productId,_that.priceVersion,_that.productName,_that.unitPrice,_that.quantity,_that.discount,_that.lineGross,_that.discountAmount,_that.lineTotal);case _:
  return null;

}
}

}

@JsonSerializable()

class _SaleItem implements SaleItem {
  const _SaleItem({required this.productId, required this.priceVersion, required this.productName, required this.unitPrice, required this.quantity, this.discount, required this.lineGross, required this.discountAmount, required this.lineTotal});
  factory _SaleItem.fromJson(Map<String, dynamic> json) => _$SaleItemFromJson(json);

@override final  String productId;
@override final  int priceVersion;
@override final  String productName;
@override final  int unitPrice;
@override final  int quantity;
@override final  Discount? discount;
@override final  int lineGross;
@override final  int discountAmount;
@override final  int lineTotal;

@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SaleItemCopyWith<_SaleItem> get copyWith => __$SaleItemCopyWithImpl<_SaleItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SaleItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SaleItem&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.priceVersion, priceVersion) || other.priceVersion == priceVersion)&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.discount, discount) || other.discount == discount)&&(identical(other.lineGross, lineGross) || other.lineGross == lineGross)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.lineTotal, lineTotal) || other.lineTotal == lineTotal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,productId,priceVersion,productName,unitPrice,quantity,discount,lineGross,discountAmount,lineTotal);

@override
String toString() {
  return 'SaleItem(productId: $productId, priceVersion: $priceVersion, productName: $productName, unitPrice: $unitPrice, quantity: $quantity, discount: $discount, lineGross: $lineGross, discountAmount: $discountAmount, lineTotal: $lineTotal)';
}

}

abstract mixin class _$SaleItemCopyWith<$Res> implements $SaleItemCopyWith<$Res> {
  factory _$SaleItemCopyWith(_SaleItem value, $Res Function(_SaleItem) _then) = __$SaleItemCopyWithImpl;
@override @useResult
$Res call({
 String productId, int priceVersion, String productName, int unitPrice, int quantity, Discount? discount, int lineGross, int discountAmount, int lineTotal
});

}
class __$SaleItemCopyWithImpl<$Res>
    implements _$SaleItemCopyWith<$Res> {
  __$SaleItemCopyWithImpl(this._self, this._then);

  final _SaleItem _self;
  final $Res Function(_SaleItem) _then;

@override @pragma('vm:prefer-inline') $Res call({Object? productId = null,Object? priceVersion = null,Object? productName = null,Object? unitPrice = null,Object? quantity = null,Object? discount = freezed,Object? lineGross = null,Object? discountAmount = null,Object? lineTotal = null,}) {
  return _then(_SaleItem(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,priceVersion: null == priceVersion ? _self.priceVersion : priceVersion // ignore: cast_nullable_to_non_nullable
as int,productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,discount: freezed == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as Discount?,lineGross: null == lineGross ? _self.lineGross : lineGross // ignore: cast_nullable_to_non_nullable
as int,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as int,lineTotal: null == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}

mixin _$Payment {

 PaymentMethod get method; int get amountPaid; int get changeAmount;@JsonKey(includeIfNull: false) String? get reference;
@JsonKey(includeIfNull: false) bool? get fundsConfirmed;
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentCopyWith<Payment> get copyWith => _$PaymentCopyWithImpl<Payment>(this as Payment, _$identity);

  Map<String, dynamic> toJson();

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Payment&&(identical(other.method, method) || other.method == method)&&(identical(other.amountPaid, amountPaid) || other.amountPaid == amountPaid)&&(identical(other.changeAmount, changeAmount) || other.changeAmount == changeAmount)&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.fundsConfirmed, fundsConfirmed) || other.fundsConfirmed == fundsConfirmed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,method,amountPaid,changeAmount,reference,fundsConfirmed);

@override
String toString() {
  return 'Payment(method: $method, amountPaid: $amountPaid, changeAmount: $changeAmount, reference: $reference, fundsConfirmed: $fundsConfirmed)';
}

}

abstract mixin class $PaymentCopyWith<$Res>  {
  factory $PaymentCopyWith(Payment value, $Res Function(Payment) _then) = _$PaymentCopyWithImpl;
@useResult
$Res call({
 PaymentMethod method, int amountPaid, int changeAmount,@JsonKey(includeIfNull: false) String? reference,@JsonKey(includeIfNull: false) bool? fundsConfirmed
});

}
class _$PaymentCopyWithImpl<$Res>
    implements $PaymentCopyWith<$Res> {
  _$PaymentCopyWithImpl(this._self, this._then);

  final Payment _self;
  final $Res Function(Payment) _then;

@pragma('vm:prefer-inline') @override $Res call({Object? method = null,Object? amountPaid = null,Object? changeAmount = null,Object? reference = freezed,Object? fundsConfirmed = freezed,}) {
  return _then(_self.copyWith(
method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as PaymentMethod,amountPaid: null == amountPaid ? _self.amountPaid : amountPaid // ignore: cast_nullable_to_non_nullable
as int,changeAmount: null == changeAmount ? _self.changeAmount : changeAmount // ignore: cast_nullable_to_non_nullable
as int,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,fundsConfirmed: freezed == fundsConfirmed ? _self.fundsConfirmed : fundsConfirmed // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}

extension PaymentPatterns on Payment {

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Payment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Payment() when $default != null:
return $default(_that);case _:
  return orElse();

}
}

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Payment value)  $default,){
final _that = this;
switch (_that) {
case _Payment():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Payment value)?  $default,){
final _that = this;
switch (_that) {
case _Payment() when $default != null:
return $default(_that);case _:
  return null;

}
}

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PaymentMethod method,  int amountPaid,  int changeAmount, @JsonKey(includeIfNull: false)  String? reference, @JsonKey(includeIfNull: false)  bool? fundsConfirmed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Payment() when $default != null:
return $default(_that.method,_that.amountPaid,_that.changeAmount,_that.reference,_that.fundsConfirmed);case _:
  return orElse();

}
}

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PaymentMethod method,  int amountPaid,  int changeAmount, @JsonKey(includeIfNull: false)  String? reference, @JsonKey(includeIfNull: false)  bool? fundsConfirmed)  $default,) {final _that = this;
switch (_that) {
case _Payment():
return $default(_that.method,_that.amountPaid,_that.changeAmount,_that.reference,_that.fundsConfirmed);case _:
  throw StateError('Unexpected subclass');

}
}

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PaymentMethod method,  int amountPaid,  int changeAmount, @JsonKey(includeIfNull: false)  String? reference, @JsonKey(includeIfNull: false)  bool? fundsConfirmed)?  $default,) {final _that = this;
switch (_that) {
case _Payment() when $default != null:
return $default(_that.method,_that.amountPaid,_that.changeAmount,_that.reference,_that.fundsConfirmed);case _:
  return null;

}
}

}

@JsonSerializable()

class _Payment implements Payment {
  const _Payment({required this.method, required this.amountPaid, required this.changeAmount, @JsonKey(includeIfNull: false) this.reference, @JsonKey(includeIfNull: false) this.fundsConfirmed});
  factory _Payment.fromJson(Map<String, dynamic> json) => _$PaymentFromJson(json);

@override final  PaymentMethod method;
@override final  int amountPaid;
@override final  int changeAmount;
@override@JsonKey(includeIfNull: false) final  String? reference;
@override@JsonKey(includeIfNull: false) final  bool? fundsConfirmed;

@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentCopyWith<_Payment> get copyWith => __$PaymentCopyWithImpl<_Payment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaymentToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Payment&&(identical(other.method, method) || other.method == method)&&(identical(other.amountPaid, amountPaid) || other.amountPaid == amountPaid)&&(identical(other.changeAmount, changeAmount) || other.changeAmount == changeAmount)&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.fundsConfirmed, fundsConfirmed) || other.fundsConfirmed == fundsConfirmed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,method,amountPaid,changeAmount,reference,fundsConfirmed);

@override
String toString() {
  return 'Payment(method: $method, amountPaid: $amountPaid, changeAmount: $changeAmount, reference: $reference, fundsConfirmed: $fundsConfirmed)';
}

}

abstract mixin class _$PaymentCopyWith<$Res> implements $PaymentCopyWith<$Res> {
  factory _$PaymentCopyWith(_Payment value, $Res Function(_Payment) _then) = __$PaymentCopyWithImpl;
@override @useResult
$Res call({
 PaymentMethod method, int amountPaid, int changeAmount,@JsonKey(includeIfNull: false) String? reference,@JsonKey(includeIfNull: false) bool? fundsConfirmed
});

}
class __$PaymentCopyWithImpl<$Res>
    implements _$PaymentCopyWith<$Res> {
  __$PaymentCopyWithImpl(this._self, this._then);

  final _Payment _self;
  final $Res Function(_Payment) _then;

@override @pragma('vm:prefer-inline') $Res call({Object? method = null,Object? amountPaid = null,Object? changeAmount = null,Object? reference = freezed,Object? fundsConfirmed = freezed,}) {
  return _then(_Payment(
method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as PaymentMethod,amountPaid: null == amountPaid ? _self.amountPaid : amountPaid // ignore: cast_nullable_to_non_nullable
as int,changeAmount: null == changeAmount ? _self.changeAmount : changeAmount // ignore: cast_nullable_to_non_nullable
as int,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,fundsConfirmed: freezed == fundsConfirmed ? _self.fundsConfirmed : fundsConfirmed // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}

mixin _$SaleInput {

 String get id; int get payloadVersion; String get receiptNumber; String get cashierId; DateTime get soldAt; String get dataEpoch; int get settingsVersion; bool get createdOffline; List<SaleItem> get items; Discount? get orderDiscount; bool get taxEnabled; int get taxRateBp; Totals get totals; Payment get payment;
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SaleInputCopyWith<SaleInput> get copyWith => _$SaleInputCopyWithImpl<SaleInput>(this as SaleInput, _$identity);

  Map<String, dynamic> toJson();

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SaleInput&&(identical(other.id, id) || other.id == id)&&(identical(other.payloadVersion, payloadVersion) || other.payloadVersion == payloadVersion)&&(identical(other.receiptNumber, receiptNumber) || other.receiptNumber == receiptNumber)&&(identical(other.cashierId, cashierId) || other.cashierId == cashierId)&&(identical(other.soldAt, soldAt) || other.soldAt == soldAt)&&(identical(other.dataEpoch, dataEpoch) || other.dataEpoch == dataEpoch)&&(identical(other.settingsVersion, settingsVersion) || other.settingsVersion == settingsVersion)&&(identical(other.createdOffline, createdOffline) || other.createdOffline == createdOffline)&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.orderDiscount, orderDiscount) || other.orderDiscount == orderDiscount)&&(identical(other.taxEnabled, taxEnabled) || other.taxEnabled == taxEnabled)&&(identical(other.taxRateBp, taxRateBp) || other.taxRateBp == taxRateBp)&&(identical(other.totals, totals) || other.totals == totals)&&(identical(other.payment, payment) || other.payment == payment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,payloadVersion,receiptNumber,cashierId,soldAt,dataEpoch,settingsVersion,createdOffline,const DeepCollectionEquality().hash(items),orderDiscount,taxEnabled,taxRateBp,totals,payment);

@override
String toString() {
  return 'SaleInput(id: $id, payloadVersion: $payloadVersion, receiptNumber: $receiptNumber, cashierId: $cashierId, soldAt: $soldAt, dataEpoch: $dataEpoch, settingsVersion: $settingsVersion, createdOffline: $createdOffline, items: $items, orderDiscount: $orderDiscount, taxEnabled: $taxEnabled, taxRateBp: $taxRateBp, totals: $totals, payment: $payment)';
}

}

abstract mixin class $SaleInputCopyWith<$Res>  {
  factory $SaleInputCopyWith(SaleInput value, $Res Function(SaleInput) _then) = _$SaleInputCopyWithImpl;
@useResult
$Res call({
 String id, int payloadVersion, String receiptNumber, String cashierId, DateTime soldAt, String dataEpoch, int settingsVersion, bool createdOffline, List<SaleItem> items, Discount? orderDiscount, bool taxEnabled, int taxRateBp, Totals totals, Payment payment
});

$PaymentCopyWith<$Res> get payment;

}
class _$SaleInputCopyWithImpl<$Res>
    implements $SaleInputCopyWith<$Res> {
  _$SaleInputCopyWithImpl(this._self, this._then);

  final SaleInput _self;
  final $Res Function(SaleInput) _then;

@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? payloadVersion = null,Object? receiptNumber = null,Object? cashierId = null,Object? soldAt = null,Object? dataEpoch = null,Object? settingsVersion = null,Object? createdOffline = null,Object? items = null,Object? orderDiscount = freezed,Object? taxEnabled = null,Object? taxRateBp = null,Object? totals = null,Object? payment = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,payloadVersion: null == payloadVersion ? _self.payloadVersion : payloadVersion // ignore: cast_nullable_to_non_nullable
as int,receiptNumber: null == receiptNumber ? _self.receiptNumber : receiptNumber // ignore: cast_nullable_to_non_nullable
as String,cashierId: null == cashierId ? _self.cashierId : cashierId // ignore: cast_nullable_to_non_nullable
as String,soldAt: null == soldAt ? _self.soldAt : soldAt // ignore: cast_nullable_to_non_nullable
as DateTime,dataEpoch: null == dataEpoch ? _self.dataEpoch : dataEpoch // ignore: cast_nullable_to_non_nullable
as String,settingsVersion: null == settingsVersion ? _self.settingsVersion : settingsVersion // ignore: cast_nullable_to_non_nullable
as int,createdOffline: null == createdOffline ? _self.createdOffline : createdOffline // ignore: cast_nullable_to_non_nullable
as bool,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<SaleItem>,orderDiscount: freezed == orderDiscount ? _self.orderDiscount : orderDiscount // ignore: cast_nullable_to_non_nullable
as Discount?,taxEnabled: null == taxEnabled ? _self.taxEnabled : taxEnabled // ignore: cast_nullable_to_non_nullable
as bool,taxRateBp: null == taxRateBp ? _self.taxRateBp : taxRateBp // ignore: cast_nullable_to_non_nullable
as int,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as Totals,payment: null == payment ? _self.payment : payment // ignore: cast_nullable_to_non_nullable
as Payment,
  ));
}
@override
@pragma('vm:prefer-inline')
$PaymentCopyWith<$Res> get payment {
  
  return $PaymentCopyWith<$Res>(_self.payment, (value) {
    return _then(_self.copyWith(payment: value));
  });
}
}

extension SaleInputPatterns on SaleInput {

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SaleInput value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SaleInput() when $default != null:
return $default(_that);case _:
  return orElse();

}
}

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SaleInput value)  $default,){
final _that = this;
switch (_that) {
case _SaleInput():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SaleInput value)?  $default,){
final _that = this;
switch (_that) {
case _SaleInput() when $default != null:
return $default(_that);case _:
  return null;

}
}

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int payloadVersion,  String receiptNumber,  String cashierId,  DateTime soldAt,  String dataEpoch,  int settingsVersion,  bool createdOffline,  List<SaleItem> items,  Discount? orderDiscount,  bool taxEnabled,  int taxRateBp,  Totals totals,  Payment payment)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SaleInput() when $default != null:
return $default(_that.id,_that.payloadVersion,_that.receiptNumber,_that.cashierId,_that.soldAt,_that.dataEpoch,_that.settingsVersion,_that.createdOffline,_that.items,_that.orderDiscount,_that.taxEnabled,_that.taxRateBp,_that.totals,_that.payment);case _:
  return orElse();

}
}

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int payloadVersion,  String receiptNumber,  String cashierId,  DateTime soldAt,  String dataEpoch,  int settingsVersion,  bool createdOffline,  List<SaleItem> items,  Discount? orderDiscount,  bool taxEnabled,  int taxRateBp,  Totals totals,  Payment payment)  $default,) {final _that = this;
switch (_that) {
case _SaleInput():
return $default(_that.id,_that.payloadVersion,_that.receiptNumber,_that.cashierId,_that.soldAt,_that.dataEpoch,_that.settingsVersion,_that.createdOffline,_that.items,_that.orderDiscount,_that.taxEnabled,_that.taxRateBp,_that.totals,_that.payment);case _:
  throw StateError('Unexpected subclass');

}
}

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int payloadVersion,  String receiptNumber,  String cashierId,  DateTime soldAt,  String dataEpoch,  int settingsVersion,  bool createdOffline,  List<SaleItem> items,  Discount? orderDiscount,  bool taxEnabled,  int taxRateBp,  Totals totals,  Payment payment)?  $default,) {final _that = this;
switch (_that) {
case _SaleInput() when $default != null:
return $default(_that.id,_that.payloadVersion,_that.receiptNumber,_that.cashierId,_that.soldAt,_that.dataEpoch,_that.settingsVersion,_that.createdOffline,_that.items,_that.orderDiscount,_that.taxEnabled,_that.taxRateBp,_that.totals,_that.payment);case _:
  return null;

}
}

}

@JsonSerializable()

class _SaleInput implements SaleInput {
  const _SaleInput({required this.id, this.payloadVersion = 1, required this.receiptNumber, required this.cashierId, required this.soldAt, required this.dataEpoch, required this.settingsVersion, this.createdOffline = false, required final  List<SaleItem> items, this.orderDiscount, required this.taxEnabled, required this.taxRateBp, required this.totals, required this.payment}): _items = items;
  factory _SaleInput.fromJson(Map<String, dynamic> json) => _$SaleInputFromJson(json);

@override final  String id;
@override@JsonKey() final  int payloadVersion;
@override final  String receiptNumber;
@override final  String cashierId;
@override final  DateTime soldAt;
@override final  String dataEpoch;
@override final  int settingsVersion;
@override@JsonKey() final  bool createdOffline;
 final  List<SaleItem> _items;
@override List<SaleItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  Discount? orderDiscount;
@override final  bool taxEnabled;
@override final  int taxRateBp;
@override final  Totals totals;
@override final  Payment payment;

@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SaleInputCopyWith<_SaleInput> get copyWith => __$SaleInputCopyWithImpl<_SaleInput>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SaleInputToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SaleInput&&(identical(other.id, id) || other.id == id)&&(identical(other.payloadVersion, payloadVersion) || other.payloadVersion == payloadVersion)&&(identical(other.receiptNumber, receiptNumber) || other.receiptNumber == receiptNumber)&&(identical(other.cashierId, cashierId) || other.cashierId == cashierId)&&(identical(other.soldAt, soldAt) || other.soldAt == soldAt)&&(identical(other.dataEpoch, dataEpoch) || other.dataEpoch == dataEpoch)&&(identical(other.settingsVersion, settingsVersion) || other.settingsVersion == settingsVersion)&&(identical(other.createdOffline, createdOffline) || other.createdOffline == createdOffline)&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.orderDiscount, orderDiscount) || other.orderDiscount == orderDiscount)&&(identical(other.taxEnabled, taxEnabled) || other.taxEnabled == taxEnabled)&&(identical(other.taxRateBp, taxRateBp) || other.taxRateBp == taxRateBp)&&(identical(other.totals, totals) || other.totals == totals)&&(identical(other.payment, payment) || other.payment == payment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,payloadVersion,receiptNumber,cashierId,soldAt,dataEpoch,settingsVersion,createdOffline,const DeepCollectionEquality().hash(_items),orderDiscount,taxEnabled,taxRateBp,totals,payment);

@override
String toString() {
  return 'SaleInput(id: $id, payloadVersion: $payloadVersion, receiptNumber: $receiptNumber, cashierId: $cashierId, soldAt: $soldAt, dataEpoch: $dataEpoch, settingsVersion: $settingsVersion, createdOffline: $createdOffline, items: $items, orderDiscount: $orderDiscount, taxEnabled: $taxEnabled, taxRateBp: $taxRateBp, totals: $totals, payment: $payment)';
}

}

abstract mixin class _$SaleInputCopyWith<$Res> implements $SaleInputCopyWith<$Res> {
  factory _$SaleInputCopyWith(_SaleInput value, $Res Function(_SaleInput) _then) = __$SaleInputCopyWithImpl;
@override @useResult
$Res call({
 String id, int payloadVersion, String receiptNumber, String cashierId, DateTime soldAt, String dataEpoch, int settingsVersion, bool createdOffline, List<SaleItem> items, Discount? orderDiscount, bool taxEnabled, int taxRateBp, Totals totals, Payment payment
});

@override $PaymentCopyWith<$Res> get payment;

}
class __$SaleInputCopyWithImpl<$Res>
    implements _$SaleInputCopyWith<$Res> {
  __$SaleInputCopyWithImpl(this._self, this._then);

  final _SaleInput _self;
  final $Res Function(_SaleInput) _then;

@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? payloadVersion = null,Object? receiptNumber = null,Object? cashierId = null,Object? soldAt = null,Object? dataEpoch = null,Object? settingsVersion = null,Object? createdOffline = null,Object? items = null,Object? orderDiscount = freezed,Object? taxEnabled = null,Object? taxRateBp = null,Object? totals = null,Object? payment = null,}) {
  return _then(_SaleInput(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,payloadVersion: null == payloadVersion ? _self.payloadVersion : payloadVersion // ignore: cast_nullable_to_non_nullable
as int,receiptNumber: null == receiptNumber ? _self.receiptNumber : receiptNumber // ignore: cast_nullable_to_non_nullable
as String,cashierId: null == cashierId ? _self.cashierId : cashierId // ignore: cast_nullable_to_non_nullable
as String,soldAt: null == soldAt ? _self.soldAt : soldAt // ignore: cast_nullable_to_non_nullable
as DateTime,dataEpoch: null == dataEpoch ? _self.dataEpoch : dataEpoch // ignore: cast_nullable_to_non_nullable
as String,settingsVersion: null == settingsVersion ? _self.settingsVersion : settingsVersion // ignore: cast_nullable_to_non_nullable
as int,createdOffline: null == createdOffline ? _self.createdOffline : createdOffline // ignore: cast_nullable_to_non_nullable
as bool,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<SaleItem>,orderDiscount: freezed == orderDiscount ? _self.orderDiscount : orderDiscount // ignore: cast_nullable_to_non_nullable
as Discount?,taxEnabled: null == taxEnabled ? _self.taxEnabled : taxEnabled // ignore: cast_nullable_to_non_nullable
as bool,taxRateBp: null == taxRateBp ? _self.taxRateBp : taxRateBp // ignore: cast_nullable_to_non_nullable
as int,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as Totals,payment: null == payment ? _self.payment : payment // ignore: cast_nullable_to_non_nullable
as Payment,
  ));
}

@override
@pragma('vm:prefer-inline')
$PaymentCopyWith<$Res> get payment {
  
  return $PaymentCopyWith<$Res>(_self.payment, (value) {
    return _then(_self.copyWith(payment: value));
  });
}
}

mixin _$VoidInfo {

 DateTime get voidedAt; String get voidedByName; String get reason;
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoidInfoCopyWith<VoidInfo> get copyWith => _$VoidInfoCopyWithImpl<VoidInfo>(this as VoidInfo, _$identity);

  Map<String, dynamic> toJson();

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VoidInfo&&(identical(other.voidedAt, voidedAt) || other.voidedAt == voidedAt)&&(identical(other.voidedByName, voidedByName) || other.voidedByName == voidedByName)&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,voidedAt,voidedByName,reason);

@override
String toString() {
  return 'VoidInfo(voidedAt: $voidedAt, voidedByName: $voidedByName, reason: $reason)';
}

}

abstract mixin class $VoidInfoCopyWith<$Res>  {
  factory $VoidInfoCopyWith(VoidInfo value, $Res Function(VoidInfo) _then) = _$VoidInfoCopyWithImpl;
@useResult
$Res call({
 DateTime voidedAt, String voidedByName, String reason
});

}
class _$VoidInfoCopyWithImpl<$Res>
    implements $VoidInfoCopyWith<$Res> {
  _$VoidInfoCopyWithImpl(this._self, this._then);

  final VoidInfo _self;
  final $Res Function(VoidInfo) _then;

@pragma('vm:prefer-inline') @override $Res call({Object? voidedAt = null,Object? voidedByName = null,Object? reason = null,}) {
  return _then(_self.copyWith(
voidedAt: null == voidedAt ? _self.voidedAt : voidedAt // ignore: cast_nullable_to_non_nullable
as DateTime,voidedByName: null == voidedByName ? _self.voidedByName : voidedByName // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}

extension VoidInfoPatterns on VoidInfo {

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VoidInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VoidInfo() when $default != null:
return $default(_that);case _:
  return orElse();

}
}

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VoidInfo value)  $default,){
final _that = this;
switch (_that) {
case _VoidInfo():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VoidInfo value)?  $default,){
final _that = this;
switch (_that) {
case _VoidInfo() when $default != null:
return $default(_that);case _:
  return null;

}
}

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime voidedAt,  String voidedByName,  String reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VoidInfo() when $default != null:
return $default(_that.voidedAt,_that.voidedByName,_that.reason);case _:
  return orElse();

}
}

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime voidedAt,  String voidedByName,  String reason)  $default,) {final _that = this;
switch (_that) {
case _VoidInfo():
return $default(_that.voidedAt,_that.voidedByName,_that.reason);case _:
  throw StateError('Unexpected subclass');

}
}

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime voidedAt,  String voidedByName,  String reason)?  $default,) {final _that = this;
switch (_that) {
case _VoidInfo() when $default != null:
return $default(_that.voidedAt,_that.voidedByName,_that.reason);case _:
  return null;

}
}

}

@JsonSerializable()

class _VoidInfo implements VoidInfo {
  const _VoidInfo({required this.voidedAt, required this.voidedByName, required this.reason});
  factory _VoidInfo.fromJson(Map<String, dynamic> json) => _$VoidInfoFromJson(json);

@override final  DateTime voidedAt;
@override final  String voidedByName;
@override final  String reason;

@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VoidInfoCopyWith<_VoidInfo> get copyWith => __$VoidInfoCopyWithImpl<_VoidInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VoidInfoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoidInfo&&(identical(other.voidedAt, voidedAt) || other.voidedAt == voidedAt)&&(identical(other.voidedByName, voidedByName) || other.voidedByName == voidedByName)&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,voidedAt,voidedByName,reason);

@override
String toString() {
  return 'VoidInfo(voidedAt: $voidedAt, voidedByName: $voidedByName, reason: $reason)';
}

}

abstract mixin class _$VoidInfoCopyWith<$Res> implements $VoidInfoCopyWith<$Res> {
  factory _$VoidInfoCopyWith(_VoidInfo value, $Res Function(_VoidInfo) _then) = __$VoidInfoCopyWithImpl;
@override @useResult
$Res call({
 DateTime voidedAt, String voidedByName, String reason
});

}
class __$VoidInfoCopyWithImpl<$Res>
    implements _$VoidInfoCopyWith<$Res> {
  __$VoidInfoCopyWithImpl(this._self, this._then);

  final _VoidInfo _self;
  final $Res Function(_VoidInfo) _then;

@override @pragma('vm:prefer-inline') $Res call({Object? voidedAt = null,Object? voidedByName = null,Object? reason = null,}) {
  return _then(_VoidInfo(
voidedAt: null == voidedAt ? _self.voidedAt : voidedAt // ignore: cast_nullable_to_non_nullable
as DateTime,voidedByName: null == voidedByName ? _self.voidedByName : voidedByName // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}

mixin _$Sale {

 String get id; String get receiptNumber; String get cashierId; DateTime get soldAt; bool get createdOffline; List<SaleItem> get items; Discount? get orderDiscount; bool get taxEnabled; int get taxRateBp; Totals get totals; Payment get payment; String get status; String get businessDate; String get storeName; String get cashierName; List<String> get reviewFlags; VoidInfo? get voidInfo;
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SaleCopyWith<Sale> get copyWith => _$SaleCopyWithImpl<Sale>(this as Sale, _$identity);

  Map<String, dynamic> toJson();

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Sale&&(identical(other.id, id) || other.id == id)&&(identical(other.receiptNumber, receiptNumber) || other.receiptNumber == receiptNumber)&&(identical(other.cashierId, cashierId) || other.cashierId == cashierId)&&(identical(other.soldAt, soldAt) || other.soldAt == soldAt)&&(identical(other.createdOffline, createdOffline) || other.createdOffline == createdOffline)&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.orderDiscount, orderDiscount) || other.orderDiscount == orderDiscount)&&(identical(other.taxEnabled, taxEnabled) || other.taxEnabled == taxEnabled)&&(identical(other.taxRateBp, taxRateBp) || other.taxRateBp == taxRateBp)&&(identical(other.totals, totals) || other.totals == totals)&&(identical(other.payment, payment) || other.payment == payment)&&(identical(other.status, status) || other.status == status)&&(identical(other.businessDate, businessDate) || other.businessDate == businessDate)&&(identical(other.storeName, storeName) || other.storeName == storeName)&&(identical(other.cashierName, cashierName) || other.cashierName == cashierName)&&const DeepCollectionEquality().equals(other.reviewFlags, reviewFlags)&&(identical(other.voidInfo, voidInfo) || other.voidInfo == voidInfo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,receiptNumber,cashierId,soldAt,createdOffline,const DeepCollectionEquality().hash(items),orderDiscount,taxEnabled,taxRateBp,totals,payment,status,businessDate,storeName,cashierName,const DeepCollectionEquality().hash(reviewFlags),voidInfo);

@override
String toString() {
  return 'Sale(id: $id, receiptNumber: $receiptNumber, cashierId: $cashierId, soldAt: $soldAt, createdOffline: $createdOffline, items: $items, orderDiscount: $orderDiscount, taxEnabled: $taxEnabled, taxRateBp: $taxRateBp, totals: $totals, payment: $payment, status: $status, businessDate: $businessDate, storeName: $storeName, cashierName: $cashierName, reviewFlags: $reviewFlags, voidInfo: $voidInfo)';
}

}

abstract mixin class $SaleCopyWith<$Res>  {
  factory $SaleCopyWith(Sale value, $Res Function(Sale) _then) = _$SaleCopyWithImpl;
@useResult
$Res call({
 String id, String receiptNumber, String cashierId, DateTime soldAt, bool createdOffline, List<SaleItem> items, Discount? orderDiscount, bool taxEnabled, int taxRateBp, Totals totals, Payment payment, String status, String businessDate, String storeName, String cashierName, List<String> reviewFlags, VoidInfo? voidInfo
});

$PaymentCopyWith<$Res> get payment;$VoidInfoCopyWith<$Res>? get voidInfo;

}
class _$SaleCopyWithImpl<$Res>
    implements $SaleCopyWith<$Res> {
  _$SaleCopyWithImpl(this._self, this._then);

  final Sale _self;
  final $Res Function(Sale) _then;

@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? receiptNumber = null,Object? cashierId = null,Object? soldAt = null,Object? createdOffline = null,Object? items = null,Object? orderDiscount = freezed,Object? taxEnabled = null,Object? taxRateBp = null,Object? totals = null,Object? payment = null,Object? status = null,Object? businessDate = null,Object? storeName = null,Object? cashierName = null,Object? reviewFlags = null,Object? voidInfo = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,receiptNumber: null == receiptNumber ? _self.receiptNumber : receiptNumber // ignore: cast_nullable_to_non_nullable
as String,cashierId: null == cashierId ? _self.cashierId : cashierId // ignore: cast_nullable_to_non_nullable
as String,soldAt: null == soldAt ? _self.soldAt : soldAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdOffline: null == createdOffline ? _self.createdOffline : createdOffline // ignore: cast_nullable_to_non_nullable
as bool,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<SaleItem>,orderDiscount: freezed == orderDiscount ? _self.orderDiscount : orderDiscount // ignore: cast_nullable_to_non_nullable
as Discount?,taxEnabled: null == taxEnabled ? _self.taxEnabled : taxEnabled // ignore: cast_nullable_to_non_nullable
as bool,taxRateBp: null == taxRateBp ? _self.taxRateBp : taxRateBp // ignore: cast_nullable_to_non_nullable
as int,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as Totals,payment: null == payment ? _self.payment : payment // ignore: cast_nullable_to_non_nullable
as Payment,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,businessDate: null == businessDate ? _self.businessDate : businessDate // ignore: cast_nullable_to_non_nullable
as String,storeName: null == storeName ? _self.storeName : storeName // ignore: cast_nullable_to_non_nullable
as String,cashierName: null == cashierName ? _self.cashierName : cashierName // ignore: cast_nullable_to_non_nullable
as String,reviewFlags: null == reviewFlags ? _self.reviewFlags : reviewFlags // ignore: cast_nullable_to_non_nullable
as List<String>,voidInfo: freezed == voidInfo ? _self.voidInfo : voidInfo // ignore: cast_nullable_to_non_nullable
as VoidInfo?,
  ));
}
@override
@pragma('vm:prefer-inline')
$PaymentCopyWith<$Res> get payment {
  
  return $PaymentCopyWith<$Res>(_self.payment, (value) {
    return _then(_self.copyWith(payment: value));
  });
}
@override
@pragma('vm:prefer-inline')
$VoidInfoCopyWith<$Res>? get voidInfo {
    if (_self.voidInfo == null) {
    return null;
  }

  return $VoidInfoCopyWith<$Res>(_self.voidInfo!, (value) {
    return _then(_self.copyWith(voidInfo: value));
  });
}
}

extension SalePatterns on Sale {

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Sale value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Sale() when $default != null:
return $default(_that);case _:
  return orElse();

}
}

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Sale value)  $default,){
final _that = this;
switch (_that) {
case _Sale():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Sale value)?  $default,){
final _that = this;
switch (_that) {
case _Sale() when $default != null:
return $default(_that);case _:
  return null;

}
}

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String receiptNumber,  String cashierId,  DateTime soldAt,  bool createdOffline,  List<SaleItem> items,  Discount? orderDiscount,  bool taxEnabled,  int taxRateBp,  Totals totals,  Payment payment,  String status,  String businessDate,  String storeName,  String cashierName,  List<String> reviewFlags,  VoidInfo? voidInfo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Sale() when $default != null:
return $default(_that.id,_that.receiptNumber,_that.cashierId,_that.soldAt,_that.createdOffline,_that.items,_that.orderDiscount,_that.taxEnabled,_that.taxRateBp,_that.totals,_that.payment,_that.status,_that.businessDate,_that.storeName,_that.cashierName,_that.reviewFlags,_that.voidInfo);case _:
  return orElse();

}
}

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String receiptNumber,  String cashierId,  DateTime soldAt,  bool createdOffline,  List<SaleItem> items,  Discount? orderDiscount,  bool taxEnabled,  int taxRateBp,  Totals totals,  Payment payment,  String status,  String businessDate,  String storeName,  String cashierName,  List<String> reviewFlags,  VoidInfo? voidInfo)  $default,) {final _that = this;
switch (_that) {
case _Sale():
return $default(_that.id,_that.receiptNumber,_that.cashierId,_that.soldAt,_that.createdOffline,_that.items,_that.orderDiscount,_that.taxEnabled,_that.taxRateBp,_that.totals,_that.payment,_that.status,_that.businessDate,_that.storeName,_that.cashierName,_that.reviewFlags,_that.voidInfo);case _:
  throw StateError('Unexpected subclass');

}
}

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String receiptNumber,  String cashierId,  DateTime soldAt,  bool createdOffline,  List<SaleItem> items,  Discount? orderDiscount,  bool taxEnabled,  int taxRateBp,  Totals totals,  Payment payment,  String status,  String businessDate,  String storeName,  String cashierName,  List<String> reviewFlags,  VoidInfo? voidInfo)?  $default,) {final _that = this;
switch (_that) {
case _Sale() when $default != null:
return $default(_that.id,_that.receiptNumber,_that.cashierId,_that.soldAt,_that.createdOffline,_that.items,_that.orderDiscount,_that.taxEnabled,_that.taxRateBp,_that.totals,_that.payment,_that.status,_that.businessDate,_that.storeName,_that.cashierName,_that.reviewFlags,_that.voidInfo);case _:
  return null;

}
}

}

@JsonSerializable()

class _Sale implements Sale {
  const _Sale({required this.id, required this.receiptNumber, required this.cashierId, required this.soldAt, this.createdOffline = false, required final  List<SaleItem> items, this.orderDiscount, required this.taxEnabled, required this.taxRateBp, required this.totals, required this.payment, required this.status, required this.businessDate, required this.storeName, required this.cashierName, final  List<String> reviewFlags = const <String>[], this.voidInfo}): _items = items,_reviewFlags = reviewFlags;
  factory _Sale.fromJson(Map<String, dynamic> json) => _$SaleFromJson(json);

@override final  String id;
@override final  String receiptNumber;
@override final  String cashierId;
@override final  DateTime soldAt;
@override@JsonKey() final  bool createdOffline;
 final  List<SaleItem> _items;
@override List<SaleItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  Discount? orderDiscount;
@override final  bool taxEnabled;
@override final  int taxRateBp;
@override final  Totals totals;
@override final  Payment payment;
@override final  String status;
@override final  String businessDate;
@override final  String storeName;
@override final  String cashierName;
 final  List<String> _reviewFlags;
@override@JsonKey() List<String> get reviewFlags {
  if (_reviewFlags is EqualUnmodifiableListView) return _reviewFlags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reviewFlags);
}

@override final  VoidInfo? voidInfo;

@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SaleCopyWith<_Sale> get copyWith => __$SaleCopyWithImpl<_Sale>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SaleToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Sale&&(identical(other.id, id) || other.id == id)&&(identical(other.receiptNumber, receiptNumber) || other.receiptNumber == receiptNumber)&&(identical(other.cashierId, cashierId) || other.cashierId == cashierId)&&(identical(other.soldAt, soldAt) || other.soldAt == soldAt)&&(identical(other.createdOffline, createdOffline) || other.createdOffline == createdOffline)&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.orderDiscount, orderDiscount) || other.orderDiscount == orderDiscount)&&(identical(other.taxEnabled, taxEnabled) || other.taxEnabled == taxEnabled)&&(identical(other.taxRateBp, taxRateBp) || other.taxRateBp == taxRateBp)&&(identical(other.totals, totals) || other.totals == totals)&&(identical(other.payment, payment) || other.payment == payment)&&(identical(other.status, status) || other.status == status)&&(identical(other.businessDate, businessDate) || other.businessDate == businessDate)&&(identical(other.storeName, storeName) || other.storeName == storeName)&&(identical(other.cashierName, cashierName) || other.cashierName == cashierName)&&const DeepCollectionEquality().equals(other._reviewFlags, _reviewFlags)&&(identical(other.voidInfo, voidInfo) || other.voidInfo == voidInfo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,receiptNumber,cashierId,soldAt,createdOffline,const DeepCollectionEquality().hash(_items),orderDiscount,taxEnabled,taxRateBp,totals,payment,status,businessDate,storeName,cashierName,const DeepCollectionEquality().hash(_reviewFlags),voidInfo);

@override
String toString() {
  return 'Sale(id: $id, receiptNumber: $receiptNumber, cashierId: $cashierId, soldAt: $soldAt, createdOffline: $createdOffline, items: $items, orderDiscount: $orderDiscount, taxEnabled: $taxEnabled, taxRateBp: $taxRateBp, totals: $totals, payment: $payment, status: $status, businessDate: $businessDate, storeName: $storeName, cashierName: $cashierName, reviewFlags: $reviewFlags, voidInfo: $voidInfo)';
}

}

abstract mixin class _$SaleCopyWith<$Res> implements $SaleCopyWith<$Res> {
  factory _$SaleCopyWith(_Sale value, $Res Function(_Sale) _then) = __$SaleCopyWithImpl;
@override @useResult
$Res call({
 String id, String receiptNumber, String cashierId, DateTime soldAt, bool createdOffline, List<SaleItem> items, Discount? orderDiscount, bool taxEnabled, int taxRateBp, Totals totals, Payment payment, String status, String businessDate, String storeName, String cashierName, List<String> reviewFlags, VoidInfo? voidInfo
});

@override $PaymentCopyWith<$Res> get payment;@override $VoidInfoCopyWith<$Res>? get voidInfo;

}
class __$SaleCopyWithImpl<$Res>
    implements _$SaleCopyWith<$Res> {
  __$SaleCopyWithImpl(this._self, this._then);

  final _Sale _self;
  final $Res Function(_Sale) _then;

@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? receiptNumber = null,Object? cashierId = null,Object? soldAt = null,Object? createdOffline = null,Object? items = null,Object? orderDiscount = freezed,Object? taxEnabled = null,Object? taxRateBp = null,Object? totals = null,Object? payment = null,Object? status = null,Object? businessDate = null,Object? storeName = null,Object? cashierName = null,Object? reviewFlags = null,Object? voidInfo = freezed,}) {
  return _then(_Sale(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,receiptNumber: null == receiptNumber ? _self.receiptNumber : receiptNumber // ignore: cast_nullable_to_non_nullable
as String,cashierId: null == cashierId ? _self.cashierId : cashierId // ignore: cast_nullable_to_non_nullable
as String,soldAt: null == soldAt ? _self.soldAt : soldAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdOffline: null == createdOffline ? _self.createdOffline : createdOffline // ignore: cast_nullable_to_non_nullable
as bool,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<SaleItem>,orderDiscount: freezed == orderDiscount ? _self.orderDiscount : orderDiscount // ignore: cast_nullable_to_non_nullable
as Discount?,taxEnabled: null == taxEnabled ? _self.taxEnabled : taxEnabled // ignore: cast_nullable_to_non_nullable
as bool,taxRateBp: null == taxRateBp ? _self.taxRateBp : taxRateBp // ignore: cast_nullable_to_non_nullable
as int,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as Totals,payment: null == payment ? _self.payment : payment // ignore: cast_nullable_to_non_nullable
as Payment,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,businessDate: null == businessDate ? _self.businessDate : businessDate // ignore: cast_nullable_to_non_nullable
as String,storeName: null == storeName ? _self.storeName : storeName // ignore: cast_nullable_to_non_nullable
as String,cashierName: null == cashierName ? _self.cashierName : cashierName // ignore: cast_nullable_to_non_nullable
as String,reviewFlags: null == reviewFlags ? _self._reviewFlags : reviewFlags // ignore: cast_nullable_to_non_nullable
as List<String>,voidInfo: freezed == voidInfo ? _self.voidInfo : voidInfo // ignore: cast_nullable_to_non_nullable
as VoidInfo?,
  ));
}

@override
@pragma('vm:prefer-inline')
$PaymentCopyWith<$Res> get payment {
  
  return $PaymentCopyWith<$Res>(_self.payment, (value) {
    return _then(_self.copyWith(payment: value));
  });
}
@override
@pragma('vm:prefer-inline')
$VoidInfoCopyWith<$Res>? get voidInfo {
    if (_self.voidInfo == null) {
    return null;
  }

  return $VoidInfoCopyWith<$Res>(_self.voidInfo!, (value) {
    return _then(_self.copyWith(voidInfo: value));
  });
}
}

// dart format on
