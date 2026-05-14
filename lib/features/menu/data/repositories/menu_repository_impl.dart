import 'package:admin_app/core/error/failures.dart';
import 'package:admin_app/features/menu/data/datasources/menu_remote_data_source.dart';
import 'package:admin_app/features/menu/data/models/category_model.dart';
import 'package:admin_app/features/menu/data/models/product_model.dart';
import 'package:admin_app/features/menu/domain/repositories/menu_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

class MenuRepositoryImpl implements MenuRepository {
  final MenuRemoteDataSource remoteDataSource;

  MenuRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<CategoryModel>>> getCategories() async {
    try {
      final categories = await remoteDataSource.getCategories();
      return Right(categories);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? "Server Error"));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CategoryModel>> createCategory(String name, String? description, String? imageUrl) async {
    try {
      final category = await remoteDataSource.createCategory({
        "name": name,
        "description": description,
        "imageUrl": imageUrl,
      });
      return Right(category);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? "Server Error"));
    }
  }

  @override
  Future<Either<Failure, CategoryModel>> updateCategory(int id, String name, String? description, String? imageUrl) async {
    try {
      final category = await remoteDataSource.updateCategory(id, {
        "name": name,
        "description": description,
        "imageUrl": imageUrl,
      });
      return Right(category);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? "Server Error"));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCategory(int id) async {
    try {
      await remoteDataSource.deleteCategory(id);
      return const Right(null);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? "Server Error"));
    }
  }

  @override
  Future<Either<Failure, List<ProductModel>>> getProducts({int? categoryId}) async {
    try {
      final products = await remoteDataSource.getProducts(categoryId != null ? {"categoryId": categoryId} : {});
      return Right(products);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? "Server Error"));
    }
  }

  @override
  Future<Either<Failure, ProductModel>> createProduct(Map<String, dynamic> data) async {
    try {
      final product = await remoteDataSource.createProduct(data);
      return Right(product);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? "Server Error"));
    }
  }

  @override
  Future<Either<Failure, ProductModel>> updateProduct(int id, Map<String, dynamic> data) async {
    try {
      final product = await remoteDataSource.updateProduct(id, data);
      return Right(product);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? "Server Error"));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProduct(int id) async {
    try {
      await remoteDataSource.deleteProduct(id);
      return const Right(null);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? "Server Error"));
    }
  }
}
