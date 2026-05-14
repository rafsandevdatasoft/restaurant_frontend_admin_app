import 'package:admin_app/features/order/data/models/order_model.dart';
import 'package:equatable/equatable.dart';

abstract class OrderState extends Equatable {
  const OrderState();
  
  @override
  List<Object?> get props => [];
}

class OrderInitial extends OrderState {}

class OrderLoading extends OrderState {}

class AllOrdersLoaded extends OrderState {
  final List<OrderModel> orders;
  const AllOrdersLoaded(this.orders);

  @override
  List<Object?> get props => [orders];
}

class OrderUpdateSuccess extends OrderState {
  final OrderModel order;
  const OrderUpdateSuccess(this.order);

  @override
  List<Object?> get props => [order];
}

class OrderFailure extends OrderState {
  final String message;
  const OrderFailure(this.message);

  @override
  List<Object?> get props => [message];
}
