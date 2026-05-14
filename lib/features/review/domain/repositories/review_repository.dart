import 'package:admin_app/core/error/failures.dart';
import 'package:admin_app/features/review/data/models/review_model.dart';
import 'package:dartz/dartz.dart';

abstract class ReviewRepository {
  Future<Either<Failure, List<ReviewModel>>> getPendingReviews();
  Future<Either<Failure, ReviewModel>> approveReview(int id);
  Future<Either<Failure, void>> deleteReview(int id);
}
