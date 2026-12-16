import '../models/public_profile.dart';
import 'api_client.dart';

class UserService {
  final ApiClient apiClient;

  UserService(this.apiClient);

  /// Usernames the server will look up: 3–30 letters, numbers, _ or -.
  static final _usernamePattern = RegExp(r'^[a-zA-Z0-9_\-]{3,30}$');

  /// Chat and reel author labels arrive as "username", "@username" or, for
  /// accounts without one, a display name. Returns a lookup-safe username, or
  /// null when the label can't be one (e.g. it contains spaces).
  static String? usernameFrom(String? label) {
    if (label == null) return null;
    final cleaned = label.trim().replaceFirst(RegExp(r'^@'), '');
    return _usernamePattern.hasMatch(cleaned) ? cleaned : null;
  }

  Future<ApiResponse<PublicProfile>> fetchProfile(String username) {
    return apiClient.getTyped<PublicProfile>(
      '/users/profile/$username',
      (json) => PublicProfile.fromJson(json),
      auth: true,
    );
  }
}
