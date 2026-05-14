import 'package:admin_app/features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'package:admin_app/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:admin_app/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:admin_app/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:admin_app/features/menu/data/datasources/menu_remote_data_source.dart';
import 'package:admin_app/features/menu/data/repositories/menu_repository_impl.dart';
import 'package:admin_app/features/menu/domain/repositories/menu_repository.dart';
import 'package:admin_app/features/menu/presentation/bloc/menu_bloc.dart';
import 'package:admin_app/features/order/data/datasources/order_remote_data_source.dart';
import 'package:admin_app/features/order/data/repositories/order_repository_impl.dart';
import 'package:admin_app/features/order/domain/repositories/order_repository.dart';
import 'package:admin_app/features/order/presentation/bloc/order_bloc.dart';
import 'package:admin_app/features/booking/data/datasources/booking_remote_data_source.dart';
import 'package:admin_app/features/booking/data/repositories/booking_repository_impl.dart';
import 'package:admin_app/features/booking/domain/repositories/booking_repository.dart';
import 'package:admin_app/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:admin_app/features/review/data/datasources/review_remote_data_source.dart';
import 'package:admin_app/features/review/data/repositories/review_repository_impl.dart';
import 'package:admin_app/features/review/domain/repositories/review_repository.dart';
import 'package:admin_app/features/review/presentation/bloc/review_bloc.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // BLoC
  sl.registerFactory(() => DashboardBloc(repository: sl()));
  sl.registerFactory(() => MenuBloc(repository: sl()));
  sl.registerFactory(() => OrderBloc(repository: sl()));
  sl.registerFactory(() => BookingBloc(repository: sl()));
  sl.registerFactory(() => ReviewBloc(repository: sl()));

  // Repository
  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<MenuRepository>(
    () => MenuRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<OrderRepository>(
    () => OrderRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<BookingRepository>(
    () => BookingRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<ReviewRepository>(
    () => ReviewRepositoryImpl(remoteDataSource: sl()),
  );

  // Data sources
  sl.registerLazySingleton(() => DashboardRemoteDataSource(sl()));
  sl.registerLazySingleton(() => MenuRemoteDataSource(sl()));
  sl.registerLazySingleton(() => OrderRemoteDataSource(sl()));
  sl.registerLazySingleton(() => BookingRemoteDataSource(sl()));
  sl.registerLazySingleton(() => ReviewRemoteDataSource(sl()));

  // Core
  sl.registerLazySingleton(() => Dio());
}
