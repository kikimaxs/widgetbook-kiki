import 'package:freezed_annotation/freezed_annotation.dart';

part 'store.freezed.dart';
part 'store.g.dart';

@freezed
abstract class Store with _$Store {
  const factory Store({
    required String id,
    required String name,
    String? address,
    String? phone,
    String? receiptFooter,
    required String timezone,
    required bool taxEnabled,
    required int taxRateBp,
    required int version,
    required int settingsVersion,
    required DateTime updatedAt,
  }) = _Store;

  factory Store.fromJson(Map<String, dynamic> json) => _$StoreFromJson(json);
}
