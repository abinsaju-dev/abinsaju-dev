
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/product.dart';

class ApiService {

  static const String apiUrl =
      'https://fakestoreapi.com/products';

  Future<List<Product>> fetchProducts() async {

    final response = await http.get(
      Uri.parse(apiUrl),
    );

    if (response.statusCode == 200) {

      final List<dynamic> data =
          jsonDecode(response.body);

      final List<Product> products = data.map<Product>((json) {
        return Product.fromJson(json as Map<String, dynamic>);
      }).toList();

      return products;

    } else {

      throw Exception('Failed to load products');

    }
  }
}
