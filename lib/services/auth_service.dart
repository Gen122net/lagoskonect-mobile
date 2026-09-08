import 'package:flutter/foundation.dart';
import '../models/user.dart';
import 'api_client.dart';
import 'storage_service.dart';

class AuthService extends ChangeNotifier {
  ApiClient? _apiClient;
  final StorageService storageService;

  User? _currentUser;
  String? _token;
  bool _isLoading = false;
  bool _isAuthenticated = false;

  ApiClient? get apiClient => _apiClient;
  User? get currentUser => _currentUser;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;

  AuthService({required this.storageService});

  void setApiClient(ApiClient client) {
    _apiClient = client;
    notifyListeners();
  }

  Future<void> init() async {
    _token = storageService.cachedToken;
    if (_token != null && _token!.isNotEmpty) {
      _isAuthenticated = storageService.isAuthenticated();
    }
    notifyListeners();
  }

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<ApiResponse<User>> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    setLoading(true);
    try {
      final response = await _apiClient!.postTyped<User>(
        '/auth/login',
        (json) => User.fromJson(json),
        body: {
          'email': email,
          'password': password,
          'rememberMe': rememberMe,
        },
      );

      if (response.isSuccess && response.data != null) {
        _currentUser = response.data;
      }
      return response;
    } finally {
      setLoading(false);
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> verifyEmail({
    required String email,
    required String code,
  }) async {
    setLoading(true);
    try {
      return await _apiClient!.postTyped<Map<String, dynamic>>(
        '/auth/verify-email',
        (json) => json as Map<String, dynamic>,
        body: {'email': email, 'code': code},
      );
    } finally {
      setLoading(false);
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> resendVerification({
    required String email,
  }) async {
    setLoading(true);
    try {
      return await _apiClient!.postTyped<Map<String, dynamic>>(
        '/auth/resend-verification',
        (json) => json as Map<String, dynamic>,
        body: {'email': email},
      );
    } finally {
      setLoading(false);
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> setup2fa({
    required String password,
    bool enable = true,
  }) async {
    setLoading(true);
    try {
      return await _apiClient!.postTyped<Map<String, dynamic>>(
        '/auth/2fa/setup',
        (json) => json as Map<String, dynamic>,
        body: {'password': password, 'enable': enable},
      );
    } finally {
      setLoading(false);
    }
  }

  Future<ApiResponse<bool>> verify2fa({
    required String email,
    required String code,
  }) async {
    setLoading(true);
    try {
      final response = await _apiClient!.postTyped<Map<String, dynamic>>(
        '/auth/2fa/verify',
        (json) => json as Map<String, dynamic>,
        body: {'email': email, 'code': code},
      );

      if (response.isSuccess) {
        final data = response.data;
        final token = data?['token'] as String?;
        final userJson = data?['user'];
        if (token != null) {
          _token = token;
          await storageService.saveToken(token);
        }
        if (userJson is Map<String, dynamic>) {
          _currentUser = User.fromJson(userJson);
          await storageService.saveUserId(_currentUser!.id);
        }
        await storageService.setAuthenticated(true);
        _isAuthenticated = true;
        notifyListeners();
      }

      return ApiResponse.success(response.isSuccess);
    } finally {
      setLoading(false);
    }
  }

  Future<ApiResponse<AuthResponse>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String lgaId,
    int? referrerId,
  }) async {
    setLoading(true);
    try {
      final response = await _apiClient!.postTyped<AuthResponse>(
        '/auth/register',
        (json) => AuthResponse.fromJson(json),
        body: {
          'name': name,
          'email': email,
          'phone': phone,
          'password': password,
          'lgaId': lgaId,
          if (referrerId != null) 'referrerId': referrerId,
        },
      );

      if (response.isSuccess && response.data != null) {
        _currentUser = response.data!.user;
        _token = response.data!.token;
        await storageService.saveToken(_token!);
        await storageService.saveUserId(_currentUser!.id);
        await storageService.setAuthenticated(true);
        _isAuthenticated = true;
        notifyListeners();
      }

      return response;
    } finally {
      setLoading(false);
    }
  }

  Future<ApiResponse<bool>> forgotPassword({
    required String email,
  }) async {
    setLoading(true);
    try {
      final response = await _apiClient!.postTyped<Map<String, dynamic>>(
        '/auth/forgot-password',
        (json) => json as Map<String, dynamic>,
        body: {'email': email},
      );
      return ApiResponse.success(response.isSuccess);
    } finally {
      setLoading(false);
    }
  }

  Future<ApiResponse<bool>> resetPassword({
    required String email,
    required String otp,
    required String password,
  }) async {
    setLoading(true);
    try {
      final response = await _apiClient!.postTyped<Map<String, dynamic>>(
        '/auth/reset-password',
        (json) => json as Map<String, dynamic>,
        body: {
          'email': email,
          'otp': otp,
          'password': password,
        },
      );
      return ApiResponse.success(response.isSuccess);
    } finally {
      setLoading(false);
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> refreshToken({
    required String refreshToken,
  }) async {
    setLoading(true);
    try {
      final response = await _apiClient!.postTyped<Map<String, dynamic>>(
        '/auth/refresh',
        (json) => json as Map<String, dynamic>,
        body: {'refreshToken': refreshToken},
      );

      if (response.isSuccess) {
        final newToken = response.data?['token'] as String?;
        if (newToken != null) {
          _token = newToken;
          await storageService.saveToken(newToken);
          notifyListeners();
        }
      }

      return response;
    } finally {
      setLoading(false);
    }
  }

  Future<ApiResponse<bool>> logout() async {
    setLoading(true);
    try {
      final response = await _apiClient!.postTyped<Map<String, dynamic>>(
        '/auth/logout',
        (json) => json as Map<String, dynamic>,
        auth: true,
      );

      await _handleLogoutCleanup();

      return ApiResponse.success(response.isSuccess);
    } finally {
      setLoading(false);
    }
  }

  Future<void> _handleLogoutCleanup() async {
    await storageService.clearAll();
    _currentUser = null;
    _token = null;
    _isAuthenticated = false;
    notifyListeners();
  }

  Future<ApiResponse<User>> fetchCurrentUser() async {
    setLoading(true);
    try {
      final response = await _apiClient!.getTyped<User>(
        '/users/me',
        (json) => User.fromJson(json),
      );

      if (response.isSuccess && response.data != null) {
        _currentUser = response.data;
        await storageService.saveUserId(_currentUser!.id);
      }

      return response;
    } finally {
      setLoading(false);
    }
  }

  void setToken(String token) {
    _token = token;
    notifyListeners();
  }

  void clearError() {}
}
