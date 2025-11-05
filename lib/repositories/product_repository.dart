import '../data/api/api_service.dart';
import '../data/database/database_helper.dart';
import '../models/product_model.dart';

class ProductRepository {
  final ApiService _apiService = ApiService();
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<List<Product>> getProducts({bool forceRefresh = false}) async {
    if (forceRefresh) {
      try {
        final products = await _apiService.fetchProducts();
        await _databaseHelper.insertProducts(products);
        return products;
      } catch (e) {
        return await _databaseHelper.getProducts();
      }
    } else {
      final cachedProducts = await _databaseHelper.getProducts();
      if (cachedProducts.isNotEmpty) {
        return cachedProducts;
      }

      try {
        final products = await _apiService.fetchProducts();
        await _databaseHelper.insertProducts(products);
        return products;
      } catch (e) {
        throw Exception('Could not load data. Please check your connection.');
      }
    }
  }

  Future<Product?> getProductById(int id) async {
    return await _databaseHelper.getProduct(id);
  }

  List<String> extractCategories(List<Product> products) {
    final categories = products
        .map((p) => p.category)
        .toSet()
        .toList()
      ..sort();
    return categories;
  }

  List<Product> filterProducts(
      List<Product> products, {
        String? searchQuery,
        String? category,
      }) {
    return products.where((product) {
      final matchesSearch = searchQuery == null ||
          searchQuery.isEmpty ||
          product.title.toLowerCase().contains(searchQuery.toLowerCase());

      final matchesCategory = category == null || product.category == category;

      return matchesSearch && matchesCategory;
    }).toList();
  }
}