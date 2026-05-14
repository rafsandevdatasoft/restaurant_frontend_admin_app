import 'package:admin_app/core/config/api_config.dart';
import 'package:admin_app/features/booking/data/models/booking_model.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'booking_remote_data_source.g.dart';

@RestApi(baseUrl: ApiConfig.baseUrl)
abstract class BookingRemoteDataSource {
  factory BookingRemoteDataSource(Dio dio, {String baseUrl}) = _BookingRemoteDataSource;

  @GET(ApiConfig.bookingsEndpoint)
  Future<List<BookingModel>> getAllBookings();

  @PUT("${ApiConfig.bookingsEndpoint}/{id}/status")
  Future<BookingModel> updateBookingStatus(@Path("id") int id, @Query("status") String status);
}
