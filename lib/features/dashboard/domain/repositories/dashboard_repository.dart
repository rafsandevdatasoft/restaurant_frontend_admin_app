import 'package:admin_app/core/error/failures.dart';
import 'package:admin_app/features/dashboard/data/models/dashboard_model.dart';
import 'package:dartz/dartz.dart';

abstract class DashboardRepository {
  Future<Either<Failure, DashboardModel>> getDashboardStats();
}
