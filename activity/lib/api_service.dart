import 'dart:convert';

import 'package:http/http.dart' as http;

import 'product.dart';

class ApiService {
  Future<List<Product>> fetchAllProducts() async {
    final response = await http
        .get(Uri.https('fakestoreapi.com', '/products'))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Unable to load products (${response.statusCode}).');
    }
    return (jsonDecode(response.body) as List<dynamic>)
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
