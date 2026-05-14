import 'package:admin_app/features/review/data/models/review_model.dart';
import 'package:equatable/equatable.dart';
import 'package:bloc/bloc.dart';
import 'package:admin_app/features/review/domain/repositories/review_repository.dart';

abstract class ReviewEvent extends Equatable {
  const ReviewEvent();
  @override
  List<Object?> get props => [];
}
class LoadPendingReviewsRequested extends ReviewEvent {}
class ApproveReviewRequested extends ReviewEvent {
  final int id;
  const ApproveReviewRequested(this.id);
}
class DeleteReviewRequested extends ReviewEvent {
  final int id;
  const DeleteReviewRequested(this.id);
}

abstract class ReviewState extends Equatable {
  const ReviewState();
  @override
  List<Object?> get props => [];
}
class ReviewInitial extends ReviewState {}
class ReviewLoading extends ReviewState {}
class PendingReviewsLoaded extends ReviewState {
  final List<ReviewModel> reviews;
  const PendingReviewsLoaded(this.reviews);
}
class ReviewActionSuccess extends ReviewState {
  final String message;
  const ReviewActionSuccess(this.message);
}
class ReviewFailure extends ReviewState {
  final String message;
  const ReviewFailure(this.message);
}

class ReviewBloc extends Bloc<ReviewEvent, ReviewState> {
  final ReviewRepository repository;
  ReviewBloc({required this.repository}) : super(ReviewInitial()) {
    on<LoadPendingReviewsRequested>((event, emit) async {
      emit(ReviewLoading());
      final result = await repository.getPendingReviews();
      result.fold(
        (failure) => emit(ReviewFailure(failure.message)),
        (reviews) => emit(PendingReviewsLoaded(reviews)),
      );
    });
    on<ApproveReviewRequested>((event, emit) async {
      emit(ReviewLoading());
      final result = await repository.approveReview(event.id);
      result.fold(
        (failure) => emit(ReviewFailure(failure.message)),
        (_) {
          emit(const ReviewActionSuccess('Review approved successfully'));
          add(LoadPendingReviewsRequested());
        },
      );
    });
    on<DeleteReviewRequested>((event, emit) async {
      emit(ReviewLoading());
      final result = await repository.deleteReview(event.id);
      result.fold(
        (failure) => emit(ReviewFailure(failure.message)),
        (_) {
          emit(const ReviewActionSuccess('Review deleted successfully'));
          add(LoadPendingReviewsRequested());
        },
      );
    });
  }
}
