import 'package:admin_app/core/config/api_config.dart';
import 'package:admin_app/features/review/data/models/review_model.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'review_remote_data_source.g.dart';

@RestApi(baseUrl: ApiConfig.baseUrl)
abstract class ReviewRemoteDataSource {
  factory ReviewRemoteDataSource(Dio dio, {String baseUrl}) = _ReviewRemoteDataSource;

  @GET("${ApiConfig.reviewsEndpoint}/pending")
  Future<List<ReviewModel>> getPendingReviews();

  @PUT("${ApiConfig.reviewsEndpoint}/{id}/approve")
  Future<ReviewModel> approveReview(@Path("id") int id);

  @DELETE("${ApiConfig.reviewsEndpoint}/{id}")
  Future<void> deleteReview(@Path("id") int id);
}
