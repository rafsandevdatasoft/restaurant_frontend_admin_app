import 'package:equatable/equatable.dart';

abstract class MenuEvent extends Equatable {
  const MenuEvent();

  @override
  List<Object?> get props => [];
}

class LoadCategoriesRequested extends MenuEvent {}

class CreateCategoryRequested extends MenuEvent {
  final String name;
  final String? description;
  final String? imageUrl;
  const CreateCategoryRequested(this.name, this.description, this.imageUrl);
}

class UpdateCategoryRequested extends MenuEvent {
  final int id;
  final String name;
  final String? description;
  final String? imageUrl;
  const UpdateCategoryRequested(this.id, this.name, this.description, this.imageUrl);
}

class DeleteCategoryRequested extends MenuEvent {
  final int id;
  const DeleteCategoryRequested(this.id);
}

class LoadProductsRequested extends MenuEvent {
  final int? categoryId;
  const LoadProductsRequested({this.categoryId});
}

class CreateProductRequested extends MenuEvent {
  final Map<String, dynamic> data;
  const CreateProductRequested(this.data);
}

class UpdateProductRequested extends MenuEvent {
  final int id;
  final Map<String, dynamic> data;
  const UpdateProductRequested(this.id, this.data);
}

class DeleteProductRequested extends MenuEvent {
  final int id;
  const DeleteProductRequested(this.id);
}
