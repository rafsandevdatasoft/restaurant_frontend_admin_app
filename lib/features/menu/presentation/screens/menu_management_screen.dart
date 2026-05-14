import 'package:admin_app/features/menu/data/models/category_model.dart';
import 'package:admin_app/features/menu/data/models/product_model.dart';
import 'package:admin_app/features/menu/presentation/bloc/menu_bloc.dart';
import 'package:admin_app/features/menu/presentation/bloc/menu_event.dart';
import 'package:admin_app/features/menu/presentation/bloc/menu_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MenuManagementScreen extends StatefulWidget {
  const MenuManagementScreen({super.key});

  @override
  State<MenuManagementScreen> createState() => _MenuManagementScreenState();
}

class _MenuManagementScreenState extends State<MenuManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        _loadData();
      }
    });
    _loadData();
  }

  void _loadData() {
    if (_tabController.index == 0) {
      context.read<MenuBloc>().add(LoadCategoriesRequested());
    } else {
      context.read<MenuBloc>().add(const LoadProductsRequested());
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Management'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.orange,
          labelColor: Colors.orange,
          tabs: const [
            Tab(icon: Icon(Icons.category), text: 'Categories'),
            Tab(icon: Icon(Icons.restaurant_menu), text: 'Products'),
          ],
        ),
      ),
      body: BlocListener<MenuBloc, MenuState>(
        listener: (context, state) {
          if (state is MenuActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            );
          } else if (state is MenuFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            );
          }
        },
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildCategoryList(),
            _buildProductList(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_tabController.index == 0) {
            _showCategoryDialog(context);
          } else {
            _showProductDialog(context);
          }
        },
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(_tabController.index == 0 ? 'Add Category' : 'Add Product'),
      ),
    );
  }

  // ─── CATEGORY LIST ──────────────────────────────────────────────────
  Widget _buildCategoryList() {
    return BlocBuilder<MenuBloc, MenuState>(
      buildWhen: (prev, curr) =>
          curr is MenuLoading ||
          curr is CategoriesLoaded ||
          curr is MenuFailure,
      builder: (context, state) {
        if (state is MenuLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is CategoriesLoaded) {
          final categories = state.categories;
          if (categories.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.category_outlined, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text('No categories yet', style: TextStyle(fontSize: 18, color: Colors.grey.shade500)),
                  const SizedBox(height: 8),
                  Text('Tap the + button to add one', style: TextStyle(color: Colors.grey.shade400)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return _buildAnimatedCategoryCard(category, index);
            },
          );
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildAnimatedCategoryCard(CategoryModel category, int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 300 + (index * 80)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange.shade400, Colors.deepOrange.shade400],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: category.imageUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(category.imageUrl!, fit: BoxFit.cover),
                  )
                : const Icon(Icons.category, color: Colors.white),
          ),
          title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
          subtitle: Text('Sort Order: ${category.sortOrder ?? 'N/A'}',
              style: TextStyle(color: Colors.grey.shade500)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(Icons.edit_outlined, color: Colors.blue.shade400),
                tooltip: 'Edit Category',
                onPressed: () => _showCategoryDialog(context, category: category),
              ),
              IconButton(
                icon: Icon(Icons.delete_outlined, color: Colors.red.shade400),
                tooltip: 'Delete Category',
                onPressed: () => _showDeleteConfirmation(
                  context,
                  'Delete Category',
                  'Are you sure you want to delete "${category.name}"? This action cannot be undone.',
                  () => context.read<MenuBloc>().add(DeleteCategoryRequested(category.id)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── PRODUCT LIST ───────────────────────────────────────────────────
  Widget _buildProductList() {
    return BlocBuilder<MenuBloc, MenuState>(
      buildWhen: (prev, curr) =>
          curr is MenuLoading ||
          curr is ProductsLoaded ||
          curr is MenuFailure,
      builder: (context, state) {
        if (state is MenuLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is ProductsLoaded) {
          final products = state.products;
          if (products.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.restaurant_menu, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text('No products yet', style: TextStyle(fontSize: 18, color: Colors.grey.shade500)),
                  const SizedBox(height: 8),
                  Text('Tap the + button to add one', style: TextStyle(color: Colors.grey.shade400)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return _buildAnimatedProductCard(product, index);
            },
          );
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildAnimatedProductCard(ProductModel product, int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 300 + (index * 80)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          leading: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey.shade200,
              image: product.imageUrls != null && product.imageUrls!.isNotEmpty
                  ? DecorationImage(
                      image: NetworkImage(product.imageUrls!.first),
                      fit: BoxFit.cover)
                  : null,
            ),
            child: product.imageUrls == null || product.imageUrls!.isEmpty
                ? Icon(Icons.fastfood, color: Colors.grey.shade400)
                : null,
          ),
          title: Row(
            children: [
              Flexible(
                child: Text(product.name,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
              ),
              const SizedBox(width: 8),
              if (!product.isAvailable)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('Unavailable',
                      style: TextStyle(fontSize: 10, color: Colors.red.shade700, fontWeight: FontWeight.bold)),
                ),
              if (product.isPopular)
                Container(
                  margin: const EdgeInsets.only(left: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('🔥 Popular',
                      style: TextStyle(fontSize: 10, color: Colors.orange.shade700, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          subtitle: Row(
            children: [
              Text('\$${product.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade700,
                  )),
              if (product.discountPrice != null) ...[
                const SizedBox(width: 8),
                Text('\$${product.discountPrice!.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 13,
                      decoration: TextDecoration.lineThrough,
                      color: Colors.grey.shade400,
                    )),
              ],
              const SizedBox(width: 8),
              Text(product.description ?? '',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                  overflow: TextOverflow.ellipsis),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(Icons.edit_outlined, color: Colors.blue.shade400),
                tooltip: 'Edit Product',
                onPressed: () => _showProductDialog(context, product: product),
              ),
              IconButton(
                icon: Icon(Icons.delete_outlined, color: Colors.red.shade400),
                tooltip: 'Delete Product',
                onPressed: () => _showDeleteConfirmation(
                  context,
                  'Delete Product',
                  'Are you sure you want to delete "${product.name}"? This action cannot be undone.',
                  () => context.read<MenuBloc>().add(DeleteProductRequested(product.id)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── CATEGORY DIALOG ───────────────────────────────────────────────
  void _showCategoryDialog(BuildContext context, {CategoryModel? category}) {
    final isEditing = category != null;
    final nameController = TextEditingController(text: category?.name ?? '');
    final imageUrlController = TextEditingController(text: category?.imageUrl ?? '');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(isEditing ? Icons.edit : Icons.add, color: Colors.orange),
            ),
            const SizedBox(width: 12),
            Text(isEditing ? 'Edit Category' : 'New Category'),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Category Name',
                    hintText: 'e.g. Appetizers, Main Course...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.label_outline),
                  ),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Name is required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: imageUrlController,
                  decoration: InputDecoration(
                    labelText: 'Image URL (optional)',
                    hintText: 'https://example.com/image.jpg',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.image_outlined),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final name = nameController.text.trim();
                final imageUrl = imageUrlController.text.trim().isEmpty
                    ? null
                    : imageUrlController.text.trim();
                if (isEditing) {
                  context.read<MenuBloc>().add(
                      UpdateCategoryRequested(category.id, name, null, imageUrl));
                } else {
                  context.read<MenuBloc>().add(
                      CreateCategoryRequested(name, null, imageUrl));
                }
                Navigator.of(dialogContext).pop();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(isEditing ? 'Update' : 'Create'),
          ),
        ],
      ),
    );
  }

  // ─── PRODUCT DIALOG ─────────────────────────────────────────────────
  void _showProductDialog(BuildContext context, {ProductModel? product}) {
    final isEditing = product != null;
    final nameController = TextEditingController(text: product?.name ?? '');
    final descController = TextEditingController(text: product?.description ?? '');
    final priceController = TextEditingController(
        text: product != null ? product.price.toStringAsFixed(2) : '');
    final discountController = TextEditingController(
        text: product?.discountPrice?.toStringAsFixed(2) ?? '');
    final categoryIdController = TextEditingController(
        text: product != null ? product.categoryId.toString() : '');
    final imageUrlController = TextEditingController(
        text: product?.imageUrls?.isNotEmpty == true ? product!.imageUrls!.first : '');

    bool isAvailable = product?.isAvailable ?? true;
    bool isPopular = product?.isPopular ?? false;
    bool isFeatured = product?.isFeatured ?? false;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(isEditing ? Icons.edit : Icons.add, color: Colors.orange),
                ),
                const SizedBox(width: 12),
                Text(isEditing ? 'Edit Product' : 'New Product'),
              ],
            ),
            content: SizedBox(
              width: 500,
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: InputDecoration(
                          labelText: 'Product Name',
                          hintText: 'e.g. Margherita Pizza',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          prefixIcon: const Icon(Icons.fastfood_outlined),
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty ? 'Name is required' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: descController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: 'Description (optional)',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          prefixIcon: const Icon(Icons.description_outlined),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: priceController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Price (\$)',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                prefixIcon: const Icon(Icons.attach_money),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) return 'Required';
                                if (double.tryParse(value) == null) return 'Invalid number';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: discountController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Discount Price',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                prefixIcon: const Icon(Icons.local_offer_outlined),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: categoryIdController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Category ID',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          prefixIcon: const Icon(Icons.category_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) return 'Required';
                          if (int.tryParse(value) == null) return 'Invalid ID';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: imageUrlController,
                        decoration: InputDecoration(
                          labelText: 'Image URL (optional)',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          prefixIcon: const Icon(Icons.image_outlined),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            SwitchListTile(
                              title: const Text('Available'),
                              subtitle: const Text('Customers can order this item'),
                              value: isAvailable,
                              activeColor: Colors.green,
                              onChanged: (v) => setDialogState(() => isAvailable = v),
                            ),
                            SwitchListTile(
                              title: const Text('Popular'),
                              subtitle: const Text('Show in Popular section'),
                              value: isPopular,
                              activeColor: Colors.orange,
                              onChanged: (v) => setDialogState(() => isPopular = v),
                            ),
                            SwitchListTile(
                              title: const Text('Featured'),
                              subtitle: const Text('Highlight on the home screen'),
                              value: isFeatured,
                              activeColor: Colors.purple,
                              onChanged: (v) => setDialogState(() => isFeatured = v),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    final data = <String, dynamic>{
                      'name': nameController.text.trim(),
                      'description': descController.text.trim().isEmpty
                          ? null
                          : descController.text.trim(),
                      'price': double.parse(priceController.text.trim()),
                      'categoryId': int.parse(categoryIdController.text.trim()),
                      'isAvailable': isAvailable,
                      'isPopular': isPopular,
                      'isFeatured': isFeatured,
                    };
                    if (discountController.text.trim().isNotEmpty) {
                      data['discountPrice'] = double.parse(discountController.text.trim());
                    }
                    final imgUrl = imageUrlController.text.trim();
                    if (imgUrl.isNotEmpty) {
                      data['imageUrls'] = [imgUrl];
                    }
                    if (isEditing) {
                      context.read<MenuBloc>().add(UpdateProductRequested(product.id, data));
                    } else {
                      context.read<MenuBloc>().add(CreateProductRequested(data));
                    }
                    Navigator.of(dialogContext).pop();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(isEditing ? 'Update' : 'Create'),
              ),
            ],
          );
        },
      ),
    );
  }

  // ─── DELETE CONFIRMATION ────────────────────────────────────────────
  void _showDeleteConfirmation(
      BuildContext context, String title, String message, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.warning_amber_rounded, color: Colors.red.shade400),
            ),
            const SizedBox(width: 12),
            Text(title),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              onConfirm();
              Navigator.of(dialogContext).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
