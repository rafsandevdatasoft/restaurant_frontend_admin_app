import 'package:admin_app/core/config/api_config.dart';
import 'package:admin_app/features/order/data/models/order_model.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'order_remote_data_source.g.dart';

@RestApi(baseUrl: ApiConfig.baseUrl)
abstract class OrderRemoteDataSource {
  factory OrderRemoteDataSource(Dio dio, {String baseUrl}) = _OrderRemoteDataSource;

  @GET(ApiConfig.ordersEndpoint)
  Future<List<OrderModel>> getAllOrders();

  @PUT("${ApiConfig.ordersEndpoint}/{id}/status")
  Future<OrderModel> updateOrderStatus(@Path("id") int id, @Query("status") String status);
}
