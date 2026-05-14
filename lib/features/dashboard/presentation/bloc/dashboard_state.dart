import 'package:admin_app/features/dashboard/data/models/dashboard_model.dart';
import 'package:equatable/equatable.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();
  
  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final DashboardModel stats;
  const DashboardLoaded(this.stats);

  @override
  List<Object?> get props => [stats];
}

class DashboardFailure extends DashboardState {
  final String message;
  const DashboardFailure(this.message);

  @override
  List<Object?> get props => [message];
}
