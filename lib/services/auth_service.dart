import 'dart:io';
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

  Future<ApiResponse<AuthResponse>> login({
    required String identifier,
    required String password,
    bool rememberMe = false,
  }) async {
    setLoading(true);
    try {
      final response = await _apiClient!.postTyped<AuthResponse>(
        '/auth/login',
        (json) => AuthResponse.fromJson(json),
        body: {
          'identifier': identifier,
          'password': password,
          'rememberMe': rememberMe,
        },
        auth: false,
      );

      if (response.isSuccess && response.data != null) {
        final authResponse = response.data!;
        if (authResponse.token.isNotEmpty) {
          _token = authResponse.token;
          await storageService.saveToken(authResponse.token);
          await storageService.setAuthenticated(true);
          _isAuthenticated = true;
        }
        if (authResponse.user.id > 0 && authResponse.user.name.isNotEmpty) {
          _currentUser = authResponse.user;
          await storageService.saveUserId(authResponse.user.id);
          await storageService.setSeenWelcome(authResponse.user.hasSeenWelcome);
        }
        notifyListeners();
      }

      return response;
    } finally {
      setLoading(false);
    }
  }

  Future<ApiResponse<AuthResponse>> verify2fa({
    required String partialToken,
    required String code,
  }) async {
    setLoading(true);
    try {
      final response = await _apiClient!.postTyped<AuthResponse>(
        '/auth/2fa/validate',
        (json) => AuthResponse.fromJson(json),
        body: {
          'partialToken': partialToken,
          'code': code,
        },
        auth: false,
      );

      if (response.isSuccess && response.data != null) {
        final authResponse = response.data!;
        if (authResponse.token.isNotEmpty) {
          _token = authResponse.token;
          await storageService.saveToken(authResponse.token);
          await storageService.setAuthenticated(true);
          _isAuthenticated = true;
        }
        if (authResponse.user.id > 0 && authResponse.user.name.isNotEmpty) {
          _currentUser = authResponse.user;
          await storageService.saveUserId(authResponse.user.id);
          await storageService.setSeenWelcome(authResponse.user.hasSeenWelcome);
        }
        notifyListeners();
      }

      return response;
    } finally {
      setLoading(false);
    }
  }

  Future<ApiResponse<bool>> verifyPhoneOtp({
    required int userId,
    required String otp,
  }) async {
    setLoading(true);
    try {
      final response = await _apiClient!.postTyped<AuthResponse>(
        '/auth/verify-phone',
        (json) => AuthResponse.fromJson(json),
        body: {
          'userId': userId,
          'otp': otp,
        },
        auth: false,
      );

      if (response.isSuccess && response.data != null) {
        _token = response.data!.token;
        _currentUser = response.data!.user;
        await storageService.saveToken(_token!);
        await storageService.saveUserId(_currentUser!.id);
        await storageService.setAuthenticated(true);
        // A freshly verified sign-up has not been through the welcome flow yet.
        await storageService.setSeenWelcome(response.data!.user.hasSeenWelcome);
        _isAuthenticated = true;
        notifyListeners();
      }

      return ApiResponse.success(response.isSuccess);
    } finally {
      setLoading(false);
    }
  }

  Future<ApiResponse<RegisterResponse>> register({
    required String name,
    required String email,
    required String username,
    required String password,
    required int lgaId,
    String? phone,
    String? gender,
    String? region,
    String? referralCode,
  }) async {
    setLoading(true);
    try {
      final body = <String, dynamic>{
        'name': name,
        'email': email,
        'username': username,
        'password': password,
        'lgaId': lgaId,
      };
      if (phone != null) body['phone'] = phone;
      if (gender != null) body['gender'] = gender;
      if (region != null) body['region'] = region;
      if (referralCode != null) body['referralCode'] = referralCode;

      return await _apiClient!.postTyped<RegisterResponse>(
        '/auth/register',
        (json) => RegisterResponse.fromJson(json),
        body: body,
        auth: false,
      );
    } finally {
      setLoading(false);
    }
  }

  Future<ApiResponse<bool>> resendOtp({
    required String identifier,
  }) async {
    setLoading(true);
    try {
      final response = await _apiClient!.postTyped<Map<String, dynamic>>(
        '/auth/resend-otp',
        (json) => json,
        body: {'identifier': identifier},
        auth: false,
      );
      return ApiResponse.success(response.isSuccess);
    } finally {
      setLoading(false);
    }
  }

  /// POST /auth/2fa/setup — no password needed, the JWT is enough. Returns
  /// {secret, otpauthUri}: `secret` for manual entry into an authenticator
  /// app, `otpauthUri` if a QR renderer is added later.
  Future<ApiResponse<Map<String, dynamic>>> setup2fa() async {
    setLoading(true);
    try {
      return await _apiClient!.postTyped<Map<String, dynamic>>(
        '/auth/2fa/setup',
        (json) => json,
        auth: true,
      );
    } finally {
      setLoading(false);
    }
  }

  /// POST /auth/2fa/confirm — verifies the first code and activates 2FA.
  /// Returns the one-time backup codes so the caller can show them to the
  /// user; they're never retrievable again after this call.
  Future<ApiResponse<List<String>>> confirm2fa({
    required String code,
  }) async {
    setLoading(true);
    try {
      final response = await _apiClient!.postTyped<Map<String, dynamic>>(
        '/auth/2fa/confirm',
        (json) => json,
        body: {'code': code},
        auth: true,
      );
      if (response.isSuccess && response.data != null) {
        final codes = (response.data!['backupCodes'] as List? ?? [])
            .map((e) => e.toString())
            .toList();
        return ApiResponse.success(codes);
      }
      return ApiResponse.error(response.error);
    } finally {
      setLoading(false);
    }
  }

  Future<ApiResponse<bool>> disable2fa({
    required String code,
  }) async {
    setLoading(true);
    try {
      final response = await _apiClient!.postTyped<Map<String, dynamic>>(
        '/auth/2fa/disable',
        (json) => json,
        body: {'code': code},
        auth: true,
      );
      if (response.isSuccess) {
        // 2FA status will be refreshed on next user fetch
      }
      return ApiResponse.success(response.isSuccess);
    } finally {
      setLoading(false);
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> check2faStatus() async {
    setLoading(true);
    try {
      return await _apiClient!.getTyped<Map<String, dynamic>>(
        '/auth/2fa/status',
        (json) => json,
        auth: true,
      );
    } finally {
      setLoading(false);
    }
  }

  Future<ApiResponse<bool>> forgotPassword({
    required String identifier,
  }) async {
    setLoading(true);
    try {
      final response = await _apiClient!.postTyped<Map<String, dynamic>>(
        '/auth/forgot-password',
        (json) => json,
        body: {'identifier': identifier},
        auth: false,
      );
      return ApiResponse.success(response.isSuccess);
    } finally {
      setLoading(false);
    }
  }

  /// POST /auth/verify-identity — validates the OTP sent by [forgotPassword]
  /// and, on success, returns a short-lived `resetToken` (15 min) to pass to
  /// [resetPassword].
  Future<ApiResponse<String>> verifyIdentity({
    required String identifier,
    required String otp,
  }) async {
    setLoading(true);
    try {
      final response = await _apiClient!.postTyped<Map<String, dynamic>>(
        '/auth/verify-identity',
        (json) => json,
        body: {'identifier': identifier, 'otp': otp},
        auth: false,
      );
      if (response.isSuccess && response.data != null) {
        return ApiResponse.success(response.data!['resetToken'] as String? ?? '');
      }
      return ApiResponse.error(response.error);
    } finally {
      setLoading(false);
    }
  }

  Future<ApiResponse<bool>> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    setLoading(true);
    try {
      final response = await _apiClient!.postTyped<Map<String, dynamic>>(
        '/auth/reset-password',
        (json) => json,
        body: {
          'resetToken': resetToken,
          'newPassword': newPassword,
        },
        auth: false,
      );
      return ApiResponse.success(response.isSuccess);
    } finally {
      setLoading(false);
    }
  }

  /// PATCH /users/me — generic profile fields (name, email, lgaId, dob, city,
  /// address, bio, bankName, bankAccountNumber, bankAccountName, idType).
  Future<ApiResponse<bool>> updateProfile(Map<String, dynamic> fields) async {
    setLoading(true);
    try {
      final response = await _apiClient!.patchTyped<User>(
        '/users/me',
        (json) => User.fromJson(json),
        body: fields,
        auth: true,
      );
      if (response.isSuccess && response.data != null) {
        _currentUser = response.data;
        notifyListeners();
        return ApiResponse.success(true);
      }
      return ApiResponse.error(response.error);
    } finally {
      setLoading(false);
    }
  }

  /// PATCH /users/me/notif-prefs — accepts any subset of: official,
  /// community, lgaAlerts, newLogin, reelLikes, reelComments, breakingNews.
  Future<ApiResponse<bool>> updateNotifPrefs(Map<String, bool> prefs) async {
    setLoading(true);
    try {
      final response = await _apiClient!.patchTyped<Map<String, dynamic>>(
        '/users/me/notif-prefs',
        (json) => json,
        body: prefs,
        auth: true,
      );
      if (response.isSuccess && response.data != null) {
        final updated = response.data!['notifPrefs'] as Map<String, dynamic>?;
        if (updated != null && _currentUser != null) {
          _currentUser = User.fromJson({
            ..._currentUser!.toJson(),
            'notifPrefs': updated,
          });
          notifyListeners();
        }
        return ApiResponse.success(true);
      }
      return ApiResponse.error(response.error);
    } finally {
      setLoading(false);
    }
  }

  /// POST /users/me/avatar — multipart field "avatar", returns the updated user.
  Future<ApiResponse<bool>> uploadAvatar(File file) async {
    setLoading(true);
    try {
      final response = await _apiClient!.uploadTyped<User>(
        '/users/me/avatar',
        (json) => User.fromJson(json),
        fieldName: 'avatar',
        file: file,
        auth: true,
      );
      if (response.isSuccess && response.data != null) {
        _currentUser = response.data;
        notifyListeners();
        return ApiResponse.success(true);
      }
      return ApiResponse.error(response.error);
    } finally {
      setLoading(false);
    }
  }

  /// POST /users/me/id-document — multipart field "document" (image or PDF,
  /// up to 10MB), returns the updated user.
  Future<ApiResponse<bool>> uploadIdDocument(File file) async {
    setLoading(true);
    try {
      final response = await _apiClient!.uploadTyped<User>(
        '/users/me/id-document',
        (json) => User.fromJson(json),
        fieldName: 'document',
        file: file,
        auth: true,
      );
      if (response.isSuccess && response.data != null) {
        _currentUser = response.data;
        notifyListeners();
        return ApiResponse.success(true);
      }
      return ApiResponse.error(response.error);
    } finally {
      setLoading(false);
    }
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

  Future<ApiResponse<bool>> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    setLoading(true);
    try {
      final response = await _apiClient!.patchTyped<Map<String, dynamic>>(
        '/users/me/password',
        (json) => json,
        body: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
        auth: true,
      );
      if (response.isSuccess) return ApiResponse.success(true);
      return ApiResponse.error(response.error);
    } finally {
      setLoading(false);
    }
  }

  /// PATCH /users/me/privacy — server only supports these two fields today
  /// (profileVisibility: public|members|private, twoFaEnabled); pass only
  /// what changed.
  Future<ApiResponse<bool>> updatePrivacy({
    String? profileVisibility,
    bool? twoFaEnabled,
  }) async {
    setLoading(true);
    try {
      final body = <String, dynamic>{};
      if (profileVisibility != null) body['profileVisibility'] = profileVisibility;
      if (twoFaEnabled != null) body['twoFaEnabled'] = twoFaEnabled;

      final response = await _apiClient!.patchTyped<User>(
        '/users/me/privacy',
        (json) => User.fromJson(json),
        body: body,
        auth: true,
      );
      if (response.isSuccess && response.data != null) {
        _currentUser = response.data;
        notifyListeners();
        return ApiResponse.success(true);
      }
      return ApiResponse.error(response.error);
    } finally {
      setLoading(false);
    }
  }

  Future<void> logout() async {
    setLoading(true);
    try {
      if (_apiClient != null && _token != null && _token!.isNotEmpty) {
        try {
          await _apiClient!.postTyped<Map<String, dynamic>>(
            '/auth/logout',
            (json) => json,
            auth: true,
          );
        } catch (_) {}
      }
    } finally {
      await _handleLogoutCleanup();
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

  /// Called when the API reports the session is dead (401). Same cleanup as a
  /// logout, minus the server call. Navigation back to /login is handled by the
  /// onUnauthenticated hook wired in main.dart.
  Future<void> handleSessionExpired() => _handleLogoutCleanup();

  /// Marks the post-sign-up welcome flow as done. The local flag is what gates
  /// the flow, so we persist that and return immediately; the server sync is
  /// best-effort and must never block navigation into the app.
  Future<void> markWelcomeSeen() async {
    await storageService.setSeenWelcome(true);
    _apiClient
        ?.postTyped<Map<String, dynamic>>(
          '/users/me/welcome-seen',
          (json) => json,
          auth: true,
        )
        .ignore();
  }

  void setToken(String token) {
    _token = token;
    notifyListeners();
  }

  void clearError() {}
}

class RegisterResponse {
  final int userId;
  final String email;
  final bool emailSent;

  RegisterResponse({
    required this.userId,
    required this.email,
    required this.emailSent,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
      userId: json['userId'] as int? ?? 0,
      email: json['email'] as String? ?? '',
      emailSent: json['emailSent'] as bool? ?? false,
    );
  }
}
