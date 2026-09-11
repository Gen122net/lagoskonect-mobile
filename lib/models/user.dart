class User {
  final int id;
  final String name;
  final String? username;
  final String? email;
  final String? phone;
  final String? gender;
  final int lgaId;
  final String? lgaName;
  final String? avatarUrl;
  final String role;
  final bool isVerified;
  final String status;
  final bool hasSeenWelcome;
  final String profileVisibility;
  final bool twoFaEnabled;
  final bool hasPassword;
  final bool mustChangePassword;
  final NotificationPreferences notifPrefs;
  final String? bio;
  final String? dob;
  final String? city;
  final String? state;
  final String? address;
  final String? referralCode;
  final int referralCount;
  final String? idDocumentUrl;
  final String createdAt;

  User({
    required this.id,
    required this.name,
    this.username,
    this.email,
    this.phone,
    this.gender,
    required this.lgaId,
    this.lgaName,
    this.avatarUrl,
    required this.role,
    required this.isVerified,
    required this.status,
    required this.hasSeenWelcome,
    required this.profileVisibility,
    required this.twoFaEnabled,
    required this.hasPassword,
    required this.mustChangePassword,
    required this.notifPrefs,
    this.bio,
    this.dob,
    this.city,
    this.state,
    this.address,
    this.referralCode,
    this.referralCount = 0,
    this.idDocumentUrl,
    required this.createdAt,
  });

  User.empty()
      : id = 0,
        name = '',
        username = null,
        email = null,
        phone = null,
        gender = null,
        lgaId = 0,
        lgaName = null,
        avatarUrl = null,
        role = 'citizen',
        isVerified = false,
        status = 'pending',
        hasSeenWelcome = false,
        profileVisibility = 'public',
        twoFaEnabled = false,
        hasPassword = false,
        mustChangePassword = false,
        notifPrefs = const NotificationPreferences(),
        bio = null,
        dob = null,
        city = null,
        state = null,
        address = null,
        referralCode = null,
        referralCount = 0,
        idDocumentUrl = null,
        createdAt = '';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      name: json['name'] as String,
      username: json['username'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      gender: json['gender'] as String?,
      lgaId: json['lgaId'] as int? ?? 0,
      lgaName: json['lgaName'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      role: json['role'] as String? ?? 'citizen',
      isVerified: json['isVerified'] as bool? ?? false,
      status: json['status'] as String? ?? 'pending',
      hasSeenWelcome: json['has_seen_welcome'] as bool? ?? false,
      profileVisibility: json['profileVisibility'] as String? ?? 'public',
      twoFaEnabled: json['twoFaEnabled'] as bool? ?? false,
      hasPassword: json['hasPassword'] as bool? ?? false,
      mustChangePassword: json['mustChangePassword'] as bool? ?? false,
      notifPrefs: NotificationPreferences.fromJson(
        json['notifPrefs'] as Map<String, dynamic>? ?? const {},
      ),
      bio: json['bio'] as String?,
      dob: json['dob'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      address: json['address'] as String?,
      referralCode: json['referralCode'] as String?,
      referralCount: json['referralCount'] as int? ?? 0,
      idDocumentUrl: json['idDocumentUrl'] as String?,
      createdAt: json['createdAt'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'username': username,
        'email': email,
        'phone': phone,
        'gender': gender,
        'lgaId': lgaId,
        'lgaName': lgaName,
        'avatarUrl': avatarUrl,
        'role': role,
        'isVerified': isVerified,
        'status': status,
        'has_seen_welcome': hasSeenWelcome,
        'profileVisibility': profileVisibility,
        'twoFaEnabled': twoFaEnabled,
        'hasPassword': hasPassword,
        'mustChangePassword': mustChangePassword,
        'notifPrefs': notifPrefs.toJson(),
        'bio': bio,
        'dob': dob,
        'city': city,
        'state': state,
        'address': address,
        'referralCode': referralCode,
        'referralCount': referralCount,
        'idDocumentUrl': idDocumentUrl,
        'createdAt': createdAt,
      };

  String get displayName => username ?? name;
  String get initials {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name.substring(0, 1).toUpperCase();
  }
}

class NotificationPreferences {
  final bool official;
  final bool community;
  final bool lgaAlerts;
  final bool newLogin;
  final bool reelLikes;
  final bool reelComments;
  final bool breakingNews;

  const NotificationPreferences({
    this.official = true,
    this.community = true,
    this.lgaAlerts = false,
    this.newLogin = true,
    this.reelLikes = true,
    this.reelComments = true,
    this.breakingNews = true,
  });

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      official: json['official'] as bool? ?? true,
      community: json['community'] as bool? ?? true,
      lgaAlerts: json['lgaAlerts'] as bool? ?? false,
      newLogin: json['newLogin'] as bool? ?? true,
      reelLikes: json['reelLikes'] as bool? ?? true,
      reelComments: json['reelComments'] as bool? ?? true,
      breakingNews: json['breakingNews'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'official': official,
        'community': community,
        'lgaAlerts': lgaAlerts,
        'newLogin': newLogin,
        'reelLikes': reelLikes,
        'reelComments': reelComments,
        'breakingNews': breakingNews,
      };
}

class AuthResponse {
  final String token;
  final String role;
  final User user;
  final bool? requires2FA;
  final String? twoFactorMethod;
  final String? partialToken;
  final bool mustChangePassword;

  AuthResponse({
    required this.token,
    required this.role,
    required this.user,
    this.requires2FA,
    this.twoFactorMethod,
    this.partialToken,
    this.mustChangePassword = false,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'] as Map<String, dynamic>?;
    return AuthResponse(
      token: json['token'] as String? ?? '',
      role: json['role'] as String? ?? 'citizen',
      user: userJson != null ? User.fromJson(userJson) : User.empty(),
      requires2FA: json['requires2FA'] as bool?,
      twoFactorMethod: json['method'] as String?,
      partialToken: json['partialToken'] as String?,
      mustChangePassword: json['mustChangePassword'] as bool? ?? false,
    );
  }

  static AuthResponse fromPartial(String partialToken) {
    return AuthResponse(token: '', role: 'citizen', user: User(
      id: 0, name: '', lgaId: 0, role: 'citizen', isVerified: false, status: 'pending',
      hasSeenWelcome: false, profileVisibility: 'public', twoFaEnabled: false,
      hasPassword: false, mustChangePassword: false, notifPrefs: NotificationPreferences(),
      createdAt: '',
    ), partialToken: partialToken);
  }
}
