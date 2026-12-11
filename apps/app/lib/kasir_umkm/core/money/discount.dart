enum DiscountType { amount, percent }

class Discount {
  const Discount(this.type, this.value);

  factory Discount.fromJson(Map<String, dynamic> json) => Discount(
        json['type'] == 'percent' ? DiscountType.percent : DiscountType.amount,
        (json['value'] as num).toInt(),
      );

  final DiscountType type;
  final int value;

  Map<String, dynamic> toJson() => {'type': type.name, 'value': value};

  @override
  bool operator ==(Object other) => other is Discount && other.type == type && other.value == value;

  @override
  int get hashCode => Object.hash(type, value);

  @override
  String toString() => 'Discount(${type.name}, $value)';
}
