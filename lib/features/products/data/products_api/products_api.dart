import 'dart:convert';
import 'package:ecommerce/core/api/end_points.dart';
import 'package:ecommerce/features/auth/data/models/error_model.dart';
import 'package:ecommerce/features/products/data/models/product_model.dart';
import 'package:http/http.dart' as http;

class ProductsApi {
  Future<List<ProductModel>> getProducts({int limit = 20, int offset = 0}) async {
    Uri url = Uri.parse(
      '${EndPoints.baseUrl}${EndPoints.getProducts}?limit=$limit&offset=$offset',
    );

    var response = await http.get(url, headers: {'Content-Type': 'application/json'});
    var jsonList = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return (jsonList as List)
          .map((item) => ProductModel.fromJson(item))
          .toList();
    } else {
      ErrorModel errorModel = ErrorModel.fromJson(jsonList);
      throw Exception(errorModel.message);
    }
  }

  Future<ProductModel> getProductById(int id) async {
    Uri url = Uri.parse('${EndPoints.baseUrl}${EndPoints.getProductById}$id');

    var response = await http.get(url, headers: {'Content-Type': 'application/json'});
    var json = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return ProductModel.fromJson(json);
    } else {
      ErrorModel errorModel = ErrorModel.fromJson(json);
      throw Exception(errorModel.message);
    }
  }

  Future<List<ProductModel>> getProductsByCategory(int categoryId) async {
    Uri url = Uri.parse(
      '${EndPoints.baseUrl}${EndPoints.getProductsByCategory}$categoryId/products',
    );

    var response = await http.get(url, headers: {'Content-Type': 'application/json'});
    var jsonList = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return (jsonList as List)
          .map((item) => ProductModel.fromJson(item))
          .toList();
    } else {
      ErrorModel errorModel = ErrorModel.fromJson(jsonList);
      throw Exception(errorModel.message);
    }
  }
}