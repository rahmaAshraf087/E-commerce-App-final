import 'package:ecommerce/core/api/end_points.dart';
import 'package:ecommerce/features/products/data/models/category_model.dart';

class ProductModel {
  int? id;
  String? title;
  double? price;
  String? description;
  List<String>? images;
  CategoryModel? category;

  ProductModel({
    this.id,
    this.title,
    this.price,
    this.description,
    this.images,
    this.category,
  });

  ProductModel.fromJson(Map<String, dynamic> json) {
    id = json[ApiKeys.id];
    title = json[ApiKeys.title];
    // السعر بييجي String أو num من الـ API دي
    price = (json[ApiKeys.price] is String)
        ? double.tryParse(json[ApiKeys.price]) ?? 0.0
        : (json[ApiKeys.price] as num?)?.toDouble() ?? 0.0;
    description = json[ApiKeys.description];
    images = json[ApiKeys.images] != null
        ? List<String>.from(json[ApiKeys.images])
        : [];
    category = json[ApiKeys.category] != null
        ? CategoryModel.fromJson(json[ApiKeys.category])
        : null;
  }

  Map<String, dynamic> toJson() {
    return {
      ApiKeys.id: id,
      ApiKeys.title: title,
      ApiKeys.price: price,
      ApiKeys.description: description,
      ApiKeys.images: images,
      ApiKeys.category: category?.toJson(),
    };
  }

  // Helper: أول صورة للمنتج
  String get firstImage {
    if (images != null && images!.isNotEmpty) {
      String img = images!.first;
      // بعض الـ images بييجوا زي ["\"url\""] — بنظفهم
      img = img.replaceAll(RegExp(r'[\[\]"\\]'), '').trim();
      return img;
    }
    return '';
  }
}