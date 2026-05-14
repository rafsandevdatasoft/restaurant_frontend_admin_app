import 'package:admin_app/core/error/failures.dart';
import 'package:admin_app/features/menu/data/models/category_model.dart';
import 'package:admin_app/features/menu/data/models/product_model.dart';
import 'package:dartz/dartz.dart';

abstract class MenuRepository {
  Future<Either<Failure, List<CategoryModel>>> getCategories();
  Future<Either<Failure, CategoryModel>> createCategory(String name, String? description, String? imageUrl);
  Future<Either<Failure, CategoryModel>> updateCategory(int id, String name, String? description, String? imageUrl);
  Future<Either<Failure, void>> deleteCategory(int id);

  Future<Either<Failure, List<ProductModel>>> getProducts({int? categoryId});
  Future<Either<Failure, ProductModel>> createProduct(Map<String, dynamic> data);
  Future<Either<Failure, ProductModel>> updateProduct(int id, Map<String, dynamic> data);
  Future<Either<Failure, void>> deleteProduct(int id);
}
