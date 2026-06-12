import 'dart:convert';
import 'package:ecommerce/core/api/local_storage.dart';
import 'package:ecommerce/features/auth/data/models/error_model.dart';
import 'package:ecommerce/features/auth/data/models/token_model.dart';
import '../../../../core/api/end_points.dart';
import 'package:http/http.dart' as http;

import '../../../products/data/models/user_model.dart';

class AuthApi {
  Future<TokenModel> login({
    required String email,
    required String password,
  }) async {
    Uri url = Uri.parse(EndPoints.baseUrl + EndPoints.login);

    Map<String, dynamic> requestBody = {
      ApiKeys.email: email,
      ApiKeys.password: password,
    };

    var response = await http.post(
      url,
      body: jsonEncode(requestBody),
      headers: {'Content-Type': 'application/json'},
    );

    var json = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      TokenModel tokenModel = TokenModel.fromJson(json);
      // ✅ حفظ الـ token في SharedPreferences
      await LocalStorage.saveTokens(
        accessToken: tokenModel.accessToken ?? '',
        refreshToken: tokenModel.refreshToken ?? '',
      );
      return tokenModel;
    } else {
      ErrorModel errorModel = ErrorModel.fromJson(json);
      throw Exception(errorModel.message);
    }
  }

  Future<UserModel> signUp({
    required String email,
    required String password,
    required String name,
    required String avatar,
  }) async {
    Uri url = Uri.parse(EndPoints.baseUrl + EndPoints.signUp);

    Map<String, dynamic> requestBody = {
      ApiKeys.email: email,
      ApiKeys.password: password,
      ApiKeys.name: name,
      ApiKeys.avatar: avatar,
    };

    var response = await http.post(
      url,
      body: jsonEncode(requestBody),
      headers: {'Content-Type': 'application/json'},
    );

    var json = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      // ✅ signup بيرجع User مش Token — صلحنا الـ bug
      return UserModel.fromJson(json);
    } else {
      ErrorModel errorModel = ErrorModel.fromJson(json);
      throw Exception(errorModel.message);
    }
  }

  Future<UserModel> getProfile() async {
    String? token = await LocalStorage.getAccessToken();
    Uri url = Uri.parse(EndPoints.baseUrl + EndPoints.getProfile);

    var response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    var json = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      UserModel user = UserModel.fromJson(json);
      // ✅ حفظ الـ userId للـ PATCH لاحقاً
      if (user.id != null) {
        await LocalStorage.saveUserId(user.id!);
      }
      return user;
    } else {
      ErrorModel errorModel = ErrorModel.fromJson(json);
      throw Exception(errorModel.message);
    }
  }
}