import 'package:bloc/bloc.dart';
import 'package:admin_app/features/menu/domain/repositories/menu_repository.dart';
import 'menu_event.dart';
import 'menu_state.dart';

class MenuBloc extends Bloc<MenuEvent, MenuState> {
  final MenuRepository repository;

  MenuBloc({required this.repository}) : super(MenuInitial()) {
    on<LoadCategoriesRequested>((event, emit) async {
      emit(MenuLoading());
      final result = await repository.getCategories();
      result.fold(
        (failure) => emit(MenuFailure(failure.message)),
        (categories) => emit(CategoriesLoaded(categories)),
      );
    });

    on<CreateCategoryRequested>((event, emit) async {
      emit(MenuLoading());
      final result = await repository.createCategory(event.name, event.description, event.imageUrl);
      result.fold(
        (failure) => emit(MenuFailure(failure.message)),
        (_) {
          emit(const MenuActionSuccess('Category created successfully'));
          add(LoadCategoriesRequested());
        },
      );
    });

    on<UpdateCategoryRequested>((event, emit) async {
      emit(MenuLoading());
      final result = await repository.updateCategory(event.id, event.name, event.description, event.imageUrl);
      result.fold(
        (failure) => emit(MenuFailure(failure.message)),
        (_) {
          emit(const MenuActionSuccess('Category updated successfully'));
          add(LoadCategoriesRequested());
        },
      );
    });

    on<DeleteCategoryRequested>((event, emit) async {
      emit(MenuLoading());
      final result = await repository.deleteCategory(event.id);
      result.fold(
        (failure) => emit(MenuFailure(failure.message)),
        (_) {
          emit(const MenuActionSuccess('Category deleted successfully'));
          add(LoadCategoriesRequested());
        },
      );
    });

    on<LoadProductsRequested>((event, emit) async {
      emit(MenuLoading());
      final result = await repository.getProducts(categoryId: event.categoryId);
      result.fold(
        (failure) => emit(MenuFailure(failure.message)),
        (products) => emit(ProductsLoaded(products)),
      );
    });

    on<CreateProductRequested>((event, emit) async {
      emit(MenuLoading());
      final result = await repository.createProduct(event.data);
      result.fold(
        (failure) => emit(MenuFailure(failure.message)),
        (_) {
          emit(const MenuActionSuccess('Product created successfully'));
          add(const LoadProductsRequested());
        },
      );
    });

    on<UpdateProductRequested>((event, emit) async {
      emit(MenuLoading());
      final result = await repository.updateProduct(event.id, event.data);
      result.fold(
        (failure) => emit(MenuFailure(failure.message)),
        (_) {
          emit(const MenuActionSuccess('Product updated successfully'));
          add(const LoadProductsRequested());
        },
      );
    });

    on<DeleteProductRequested>((event, emit) async {
      emit(MenuLoading());
      final result = await repository.deleteProduct(event.id);
      result.fold(
        (failure) => emit(MenuFailure(failure.message)),
        (_) {
          emit(const MenuActionSuccess('Product deleted successfully'));
          add(const LoadProductsRequested());
        },
      );
    });
  }
}
