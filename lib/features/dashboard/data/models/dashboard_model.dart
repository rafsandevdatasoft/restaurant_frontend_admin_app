import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'dashboard_model.g.dart';

@JsonSerializable()
class DashboardModel extends Equatable {
  final int totalOrders;
  final double totalRevenue;
  final int totalCustomers;
  final int totalProducts;
  final Map<String, int> ordersByStatus;
  final int pendingBookings;

  const DashboardModel({
    required this.totalOrders,
    required this.totalRevenue,
    required this.totalCustomers,
    required this.totalProducts,
    required this.ordersByStatus,
    required this.pendingBookings,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) => _$DashboardModelFromJson(json);
  Map<String, dynamic> toJson() => _$DashboardModelToJson(this);

  @override
  List<Object?> get props => [totalOrders, totalRevenue, totalCustomers, totalProducts, ordersByStatus, pendingBookings];
}
