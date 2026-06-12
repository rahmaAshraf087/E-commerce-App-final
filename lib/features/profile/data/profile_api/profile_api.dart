import 'dart:convert';
import 'dart:io';
import 'package:ecommerce/core/api/end_points.dart';
import 'package:ecommerce/core/api/local_storage.dart';
import 'package:ecommerce/features/auth/data/models/error_model.dart';
import 'package:http/http.dart' as http;

import '../../../products/data/models/user_model.dart';

class ProfileApi {
  /// رفع صورة على الـ API وبيرجع الـ URL بتاعها
  Future<String> uploadPhoto(File imageFile) async {
    Uri url = Uri.parse(EndPoints.baseUrl + EndPoints.uploadFile);
    String? token = await LocalStorage.getAccessToken();

    var request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';
    request.files.add(
      await http.MultipartFile.fromPath('file', imageFile.path),
    );

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);
    var json = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      // الـ API بترجع { location: "url", originalname: "..." }
      return json[ApiKeys.location] as String;
    } else {
      throw Exception('فشل رفع الصورة: ${response.statusCode}');
    }
  }

  /// تحديث الـ avatar في البروفايل على السيرفر
  Future<UserModel> updateUserAvatar({
    required int userId,
    required String avatarUrl,
  }) async {
    Uri url = Uri.parse('${EndPoints.baseUrl}${EndPoints.updateUser}$userId');
    String? token = await LocalStorage.getAccessToken();

    var response = await http.patch(
      url,
      body: jsonEncode({ApiKeys.avatar: avatarUrl}),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    var json = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return UserModel.fromJson(json);
    } else {
      ErrorModel errorModel = ErrorModel.fromJson(json);
      throw Exception(errorModel.message);
    }
  }
}