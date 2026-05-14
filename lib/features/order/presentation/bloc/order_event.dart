import 'package:equatable/equatable.dart';

abstract class OrderEvent extends Equatable {
  const OrderEvent();

  @override
  List<Object?> get props => [];
}

class LoadAllOrdersRequested extends OrderEvent {}

class UpdateOrderStatusRequested extends OrderEvent {
  final int orderId;
  final String status;

  const UpdateOrderStatusRequested(this.orderId, this.status);

  @override
  List<Object?> get props => [orderId, status];
}
