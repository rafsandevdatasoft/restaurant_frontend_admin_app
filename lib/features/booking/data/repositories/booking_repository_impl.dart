import 'package:admin_app/core/error/failures.dart';
import 'package:admin_app/features/booking/data/datasources/booking_remote_data_source.dart';
import 'package:admin_app/features/booking/data/models/booking_model.dart';
import 'package:admin_app/features/booking/domain/repositories/booking_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

class BookingRepositoryImpl implements BookingRepository {
  final BookingRemoteDataSource remoteDataSource;

  BookingRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<BookingModel>>> getAllBookings() async {
    try {
      final bookings = await remoteDataSource.getAllBookings();
      return Right(bookings);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? "Server Error"));
    }
  }

  @override
  Future<Either<Failure, BookingModel>> updateBookingStatus(int id, String status) async {
    try {
      final booking = await remoteDataSource.updateBookingStatus(id, status);
      return Right(booking);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? "Server Error"));
    }
  }
}
