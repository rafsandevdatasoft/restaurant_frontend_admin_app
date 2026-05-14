import 'package:admin_app/core/error/failures.dart';
import 'package:admin_app/features/review/data/datasources/review_remote_data_source.dart';
import 'package:admin_app/features/review/data/models/review_model.dart';
import 'package:admin_app/features/review/domain/repositories/review_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

class ReviewRepositoryImpl implements ReviewRepository {
  final ReviewRemoteDataSource remoteDataSource;

  ReviewRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<ReviewModel>>> getPendingReviews() async {
    try {
      final reviews = await remoteDataSource.getPendingReviews();
      return Right(reviews);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? "Server Error"));
    }
  }

  @override
  Future<Either<Failure, ReviewModel>> approveReview(int id) async {
    try {
      final review = await remoteDataSource.approveReview(id);
      return Right(review);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? "Server Error"));
    }
  }

  @override
  Future<Either<Failure, void>> deleteReview(int id) async {
    try {
      await remoteDataSource.deleteReview(id);
      return const Right(null);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? "Server Error"));
    }
  }
}
