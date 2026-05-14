import 'package:admin_app/core/error/failures.dart';
import 'package:admin_app/features/order/data/models/order_model.dart';
import 'package:dartz/dartz.dart';

abstract class OrderRepository {
  Future<Either<Failure, List<OrderModel>>> getAllOrders();
  Future<Either<Failure, OrderModel>> updateOrderStatus(int orderId, String status);
}
