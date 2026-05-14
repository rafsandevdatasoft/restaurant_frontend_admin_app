import 'package:bloc/bloc.dart';
import 'package:admin_app/features/order/domain/repositories/order_repository.dart';
import 'order_event.dart';
import 'order_state.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final OrderRepository repository;

  OrderBloc({required this.repository}) : super(OrderInitial()) {
    on<LoadAllOrdersRequested>((event, emit) async {
      emit(OrderLoading());
      final result = await repository.getAllOrders();
      result.fold(
        (failure) => emit(OrderFailure(failure.message)),
        (orders) => emit(AllOrdersLoaded(orders)),
      );
    });

    on<UpdateOrderStatusRequested>((event, emit) async {
      emit(OrderLoading());
      final result = await repository.updateOrderStatus(event.orderId, event.status);
      result.fold(
        (failure) => emit(OrderFailure(failure.message)),
        (order) {
          emit(OrderUpdateSuccess(order));
          add(LoadAllOrdersRequested()); // Refresh list
        },
      );
    });
  }
}
