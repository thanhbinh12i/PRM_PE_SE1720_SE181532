import '../data/database/database_helper.dart';
import '../models/product_model.dart';

class FavoriteRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<List<Product>> getFavorites() async {
    return await _databaseHelper.getFavorites();
  }

  Future<bool> isFavorite(int productId) async {
    return await _databaseHelper.isFavorite(productId);
  }

  Future<void> addFavorite(Product product) async {
    await _databaseHelper.addFavorite(product);
  }

  Future<void> removeFavorite(int productId) async {
    await _databaseHelper.removeFavorite(productId);
  }

  Future<void> toggleFavorite(Product product) async {
    final isFav = await isFavorite(product.id);
    if (isFav) {
      await removeFavorite(product.id);
    } else {
      await addFavorite(product);
    }
  }

  List<String> extractCategories(List<Product> favorites) {
    final categories = favorites
        .map((p) => p.category)
        .toSet()
        .toList()
      ..sort();
    return categories;
  }

  List<Product> filterFavorites(
      List<Product> favorites, {
        String? searchQuery,
        String? category,
      }) {
    return favorites.where((product) {
      final matchesSearch = searchQuery == null ||
          searchQuery.isEmpty ||
          product.title.toLowerCase().contains(searchQuery.toLowerCase());

      final matchesCategory = category == null || product.category == category;

      return matchesSearch && matchesCategory;
    }).toList();
  }
}