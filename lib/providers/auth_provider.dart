import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/login_model.dart';

class AuthProvider with ChangeNotifier {
  LoginModel? _loginModel;
  bool _isLoading = false;
  String? _errorMessage;

  LoginModel? get loginModel => _loginModel;
  String? get token => _loginModel?.token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated =>
      _loginModel != null && _loginModel!.token.isNotEmpty;

  Future<void> initializeAuth() async {
    final isAuthenticated = await AuthService.isAuthenticated();
    if (isAuthenticated) {
      final token = await AuthService.getCurrentToken();
      final user = await AuthService.getCurrentUser();

      if (token != null && user != null) {
        _loginModel = LoginModel(
          status: true,
          message: 'Authenticated',
          token: token,
          isSuperuser: false,
          userDetails: UserDetails(
            id: user['id'],
            lastLogin: null,
            name: user['name'],
            phone: '',
            address: '',
            mail: '',
            username: '',
            password: '',
            passwordText: '',
            admin: 0,
            isAdmin: false,
            isActive: true,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
            branch: null,
          ),
        );
        notifyListeners();
      }
    }
  }

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final loginModel = await AuthService.login(username, password);

      if (loginModel != null && loginModel.status) {
        _loginModel = loginModel;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = loginModel?.message ?? 'Login failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Login failed: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await AuthService.logout();
    _loginModel = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
