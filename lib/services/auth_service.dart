import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/app_constants.dart';
import '../models/login_model.dart';
import 'token_service.dart';

class AuthService {
  // Login use r and save tokens
  static Future<LoginModel?> login(String username, String password) async {
    try {
      final uri = Uri.parse(
        '${AppConstants.baseUrl}${AppConstants.loginEndpoint}',
      );

      var request = http.MultipartRequest('POST', uri);
      request.fields.addAll({'username': username, 'password': password});

      http.StreamedResponse streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final loginModel = LoginModel.fromJson(jsonData);

        if (loginModel.status && loginModel.token.isNotEmpty) {
          // Save tokean and user info to secure storage
          await TokenService.saveToken(
            loginModel.token,
            userId: loginModel.userDetails.id,
            userName: loginModel.userDetails.name,
          );
          return loginModel;
        }
      }
      return null;
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  // Logout user
  static Future<void> logout() async {
    await TokenService.clearAll();
  }

  // Get current token
  static Future<String?> getCurrentToken() async {
    return await TokenService.getToken();
  }

  // Check if user is authenticated
  static Future<bool> isAuthenticated() async {
    return await TokenService.isLoggedIn();
  }

  // Get current user info
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    final userId = await TokenService.getUserId();
    final userName = await TokenService.getUserName();

    if (userId != null && userName != null) {
      return {'id': userId, 'name': userName};
    }
    return null;
  }
}
