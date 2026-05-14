import 'package:admin_app/core/config/api_config.dart';
import 'package:admin_app/features/menu/data/models/category_model.dart';
import 'package:admin_app/features/menu/data/models/product_model.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'menu_remote_data_source.g.dart';

@RestApi(baseUrl: ApiConfig.baseUrl)
abstract class MenuRemoteDataSource {
  factory MenuRemoteDataSource(Dio dio, {String baseUrl}) = _MenuRemoteDataSource;

  @GET(ApiConfig.categoriesEndpoint)
  Future<List<CategoryModel>> getCategories();

  @POST(ApiConfig.categoriesEndpoint)
  Future<CategoryModel> createCategory(@Body() Map<String, dynamic> body);

  @PUT("${ApiConfig.categoriesEndpoint}/{id}")
  Future<CategoryModel> updateCategory(@Path("id") int id, @Body() Map<String, dynamic> body);

  @DELETE("${ApiConfig.categoriesEndpoint}/{id}")
  Future<void> deleteCategory(@Path("id") int id);

  @GET(ApiConfig.productsEndpoint)
  Future<List<ProductModel>> getProducts(@Queries() Map<String, dynamic> queries);

  @POST(ApiConfig.productsEndpoint)
  Future<ProductModel> createProduct(@Body() Map<String, dynamic> body);

  @PUT("${ApiConfig.productsEndpoint}/{id}")
  Future<ProductModel> updateProduct(@Path("id") int id, @Body() Map<String, dynamic> body);

  @DELETE("${ApiConfig.productsEndpoint}/{id}")
  Future<void> deleteProduct(@Path("id") int id);
}
