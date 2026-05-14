import 'package:admin_app/core/error/failures.dart';
import 'package:admin_app/features/booking/data/models/booking_model.dart';
import 'package:dartz/dartz.dart';

abstract class BookingRepository {
  Future<Either<Failure, List<BookingModel>>> getAllBookings();
  Future<Either<Failure, BookingModel>> updateBookingStatus(int id, String status);
}
