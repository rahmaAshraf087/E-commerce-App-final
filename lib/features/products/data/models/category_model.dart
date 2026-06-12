import 'package:ecommerce/core/api/end_points.dart';

class CategoryModel {
  int? id;
  String? name;
  String? image;

  CategoryModel({this.id, this.name, this.image});

  CategoryModel.fromJson(Map<String, dynamic> json) {
    id = json[ApiKeys.categoryId];
    name = json[ApiKeys.categoryName];
    image = json[ApiKeys.categoryImage];
  }

  Map<String, dynamic> toJson() {
    return {
      ApiKeys.categoryId: id,
      ApiKeys.categoryName: name,
      ApiKeys.categoryImage: image,
    };
  }
}