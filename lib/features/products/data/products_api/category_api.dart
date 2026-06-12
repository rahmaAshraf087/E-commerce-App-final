import 'dart:convert';
import 'package:ecommerce/core/api/end_points.dart';
import 'package:ecommerce/features/auth/data/models/error_model.dart';
import 'package:ecommerce/features/products/data/models/category_model.dart';
import 'package:http/http.dart' as http;

class CategoriesApi {
  Future<List<CategoryModel>> getCategories() async {
    Uri url = Uri.parse(EndPoints.baseUrl + EndPoints.getCategories);

    var response = await http.get(url, headers: {'Content-Type': 'application/json'});
    var jsonList = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return (jsonList as List)
          .map((item) => CategoryModel.fromJson(item))
          .toList();
    } else {
      ErrorModel errorModel = ErrorModel.fromJson(jsonList);
      throw Exception(errorModel.message);
    }
  }
}