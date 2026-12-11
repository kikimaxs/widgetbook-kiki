// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'store.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Store _$StoreFromJson(Map<String, dynamic> json) => _Store(
  id: json['id'] as String,
  name: json['name'] as String,
  address: json['address'] as String?,
  phone: json['phone'] as String?,
  receiptFooter: json['receiptFooter'] as String?,
  timezone: json['timezone'] as String,
  taxEnabled: json['taxEnabled'] as bool,
  taxRateBp: (json['taxRateBp'] as num).toInt(),
  version: (json['version'] as num).toInt(),
  settingsVersion: (json['settingsVersion'] as num).toInt(),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$StoreToJson(_Store instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'address': instance.address,
  'phone': instance.phone,
  'receiptFooter': instance.receiptFooter,
  'timezone': instance.timezone,
  'taxEnabled': instance.taxEnabled,
  'taxRateBp': instance.taxRateBp,
  'version': instance.version,
  'settingsVersion': instance.settingsVersion,
  'updatedAt': instance.updatedAt.toIso8601String(),
};
