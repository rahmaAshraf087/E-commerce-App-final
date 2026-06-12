import 'package:ecommerce/core/api/end_points.dart';

class UserModel {
  int? id;
  String? name;
  String? email;
  String? avatar;
  String? role;

  UserModel({this.id, this.name, this.email, this.avatar, this.role});

  UserModel.fromJson(Map<String, dynamic> json) {
    id = json[ApiKeys.userId];
    name = json[ApiKeys.name];
    email = json[ApiKeys.email];
    avatar = json[ApiKeys.userAvatar];
    role = json[ApiKeys.userRole];
  }

  Map<String, dynamic> toJson() {
    return {
      ApiKeys.userId: id,
      ApiKeys.name: name,
      ApiKeys.email: email,
      ApiKeys.userAvatar: avatar,
      ApiKeys.userRole: role,
    };
  }
}