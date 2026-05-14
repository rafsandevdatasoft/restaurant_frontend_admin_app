import 'package:bloc/bloc.dart';
import 'package:admin_app/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardRepository repository;

  DashboardBloc({required this.repository}) : super(DashboardInitial()) {
    on<LoadDashboardStatsRequested>((event, emit) async {
      emit(DashboardLoading());
      final result = await repository.getDashboardStats();
      result.fold(
        (failure) => emit(DashboardFailure(failure.message)),
        (stats) => emit(DashboardLoaded(stats)),
      );
    });
  }
}
