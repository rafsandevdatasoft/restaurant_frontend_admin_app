// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DashboardModel _$DashboardModelFromJson(Map<String, dynamic> json) =>
    DashboardModel(
      totalOrders: (json['totalOrders'] as num).toInt(),
      totalRevenue: (json['totalRevenue'] as num).toDouble(),
      totalCustomers: (json['totalCustomers'] as num).toInt(),
      totalProducts: (json['totalProducts'] as num).toInt(),
      ordersByStatus: Map<String, int>.from(json['ordersByStatus'] as Map),
      pendingBookings: (json['pendingBookings'] as num).toInt(),
    );

Map<String, dynamic> _$DashboardModelToJson(DashboardModel instance) =>
    <String, dynamic>{
      'totalOrders': instance.totalOrders,
      'totalRevenue': instance.totalRevenue,
      'totalCustomers': instance.totalCustomers,
      'totalProducts': instance.totalProducts,
      'ordersByStatus': instance.ordersByStatus,
      'pendingBookings': instance.pendingBookings,
    };
