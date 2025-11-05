import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/product_model.dart';

class ApiService {
  static const String baseUrl = 'https://dummyjson.com';

  Future<List<Product>> fetchProducts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products?limit=30'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final productsJson = data['products'] as List;

        return productsJson.map((json) {
          return Product(
            id: json['id'],
            title: json['title'],
            description: json['description'],
            price: (json['price'] as num).toDouble(),
            category: json['category'],
            image: json['thumbnail'] ?? json['images'][0],
            rating: (json['rating'] as num).toDouble(),
            stock: json['stock'],
          );
        }).toList();
      } else {
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Product?> fetchProductById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products/$id'),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return Product(
          id: json['id'],
          title: json['title'],
          description: json['description'],
          price: (json['price'] as num).toDouble(),
          category: json['category'],
          image: json['thumbnail'] ?? json['images'][0],
          rating: (json['rating'] as num).toDouble(),
          stock: json['stock'],
        );
      }
      return null;
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}