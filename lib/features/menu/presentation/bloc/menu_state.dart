import 'package:admin_app/features/menu/data/models/category_model.dart';
import 'package:admin_app/features/menu/data/models/product_model.dart';
import 'package:equatable/equatable.dart';

abstract class MenuState extends Equatable {
  const MenuState();
  
  @override
  List<Object?> get props => [];
}

class MenuInitial extends MenuState {}

class MenuLoading extends MenuState {}

class CategoriesLoaded extends MenuState {
  final List<CategoryModel> categories;
  const CategoriesLoaded(this.categories);

  @override
  List<Object?> get props => [categories];
}

class ProductsLoaded extends MenuState {
  final List<ProductModel> products;
  const ProductsLoaded(this.products);

  @override
  List<Object?> get props => [products];
}

class MenuActionSuccess extends MenuState {
  final String message;
  const MenuActionSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class MenuFailure extends MenuState {
  final String message;
  const MenuFailure(this.message);

  @override
  List<Object?> get props => [message];
}
