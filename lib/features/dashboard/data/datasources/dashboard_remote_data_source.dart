import 'package:admin_app/core/config/api_config.dart';
import 'package:admin_app/features/dashboard/data/models/dashboard_model.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'dashboard_remote_data_source.g.dart';

@RestApi(baseUrl: ApiConfig.baseUrl)
abstract class DashboardRemoteDataSource {
  factory DashboardRemoteDataSource(Dio dio, {String baseUrl}) = _DashboardRemoteDataSource;

  @GET("/admin/dashboard")
  Future<DashboardModel> getDashboardStats();
}
