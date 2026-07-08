class Coupon {
  final int id;
  final String code;
  final String discountType;
  final double discountValue;
  final double? minOrderAmount;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? usageLimit;
  final bool isActive;

  Coupon({
    required this.id,
    required this.code,
    required this.discountType,
    required this.discountValue,
    this.minOrderAmount,
    this.startDate,
    this.endDate,
    this.usageLimit,
    required this.isActive,
  });
}
