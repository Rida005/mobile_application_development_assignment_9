import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../models/product.dart';

class ProductService {
  Future<List<Product>> fetchProducts() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.baseUrl),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      } else if (response.statusCode == 404) {
        return [];
      } else {
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching products: $e');
    }
  }

  Future<Product> createProduct(Product product) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(product.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Product.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 400) {
        throw Exception('Bad request: Invalid product data');
      } else if (response.statusCode == 503) {
        throw Exception('Service unavailable: Please try again later');
      } else {
        throw Exception('Failed to create product: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating product: $e');
    }
  }

  Future<Product> updateProduct(Product product) async {
    if (product.id == null) {
      throw Exception('Product ID is required for update');
    }

    try {
      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}/${product.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(product.toJson()),
      );

      if (response.statusCode == 200) {
        if (response.body.isNotEmpty) {
          return product.copyWith(
            id: jsonDecode(response.body)['_id'] as String?,
          );
        }
        return product;
      } else if (response.statusCode == 400) {
        throw Exception('Bad request: Invalid product data');
      } else if (response.statusCode == 404) {
        throw Exception('Product not found');
      } else if (response.statusCode == 503) {
        throw Exception('Service unavailable: Please try again later');
      } else {
        throw Exception('Failed to update product: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating product: $e');
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConstants.baseUrl}/$id'),
      );

      if (response.statusCode == 200) {
        return;
      } else if (response.statusCode == 404) {
        throw Exception('Product not found');
      } else if (response.statusCode == 503) {
        throw Exception('Service unavailable: Please try again later');
      } else {
        throw Exception('Failed to delete product: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting product: $e');
    }
  }
}