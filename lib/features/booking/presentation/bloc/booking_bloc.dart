import 'package:admin_app/features/booking/data/models/booking_model.dart';
import 'package:equatable/equatable.dart';
import 'package:bloc/bloc.dart';
import 'package:admin_app/features/booking/domain/repositories/booking_repository.dart';

abstract class BookingEvent extends Equatable {
  const BookingEvent();
  @override
  List<Object?> get props => [];
}
class LoadAllBookingsRequested extends BookingEvent {}
class UpdateBookingStatusRequested extends BookingEvent {
  final int id;
  final String status;
  const UpdateBookingStatusRequested(this.id, this.status);
}

abstract class BookingState extends Equatable {
  const BookingState();
  @override
  List<Object?> get props => [];
}
class BookingInitial extends BookingState {}
class BookingLoading extends BookingState {}
class AllBookingsLoaded extends BookingState {
  final List<BookingModel> bookings;
  const AllBookingsLoaded(this.bookings);
}
class BookingActionSuccess extends BookingState {
  final String message;
  const BookingActionSuccess(this.message);
}
class BookingFailure extends BookingState {
  final String message;
  const BookingFailure(this.message);
}

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  final BookingRepository repository;
  BookingBloc({required this.repository}) : super(BookingInitial()) {
    on<LoadAllBookingsRequested>((event, emit) async {
      emit(BookingLoading());
      final result = await repository.getAllBookings();
      result.fold(
        (failure) => emit(BookingFailure(failure.message)),
        (bookings) => emit(AllBookingsLoaded(bookings)),
      );
    });
    on<UpdateBookingStatusRequested>((event, emit) async {
      emit(BookingLoading());
      final result = await repository.updateBookingStatus(event.id, event.status);
      result.fold(
        (failure) => emit(BookingFailure(failure.message)),
        (_) {
          emit(BookingActionSuccess('Booking ${event.status.toLowerCase()} successfully'));
          add(LoadAllBookingsRequested());
        },
      );
    });
  }
}
