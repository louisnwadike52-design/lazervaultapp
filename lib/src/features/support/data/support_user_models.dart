/// A PII-SAFE user as the support agent directory shows it.
///
/// The backend (admin-gateway `/api/v1/admin/support/users`) returns ONLY these
/// fields — name, username, email, phone, onboarding state and dates. It never
/// carries government IDs (BVN/NIN), balances, devices or secrets, so an agent's
/// handset cannot hold them. Keep this model aligned with that allow-list: a
/// field that is not returned must not be invented here.
class SupportUser {
  final String id;
  final String firstName;
  final String lastName;
  final String username;
  final String email;
  final String phone;
  final String countryCode;
  final int kycTier;
  final String signupStatus;
  final bool emailVerified;
  final bool phoneVerified;
  final String referredByCode;
  final DateTime? createdAt;
  final DateTime? lastLoginAt;
  final String deletionStatus;

  const SupportUser({
    required this.id,
    this.firstName = '',
    this.lastName = '',
    this.username = '',
    this.email = '',
    this.phone = '',
    this.countryCode = '',
    this.kycTier = 0,
    this.signupStatus = '',
    this.emailVerified = false,
    this.phoneVerified = false,
    this.referredByCode = '',
    this.createdAt,
    this.lastLoginAt,
    this.deletionStatus = '',
  });

  /// Best display name: full name, else @username, else the email.
  String get fullName {
    final n = '$firstName $lastName'.trim();
    if (n.isNotEmpty) return n;
    if (username.trim().isNotEmpty) return '@${username.trim()}';
    return email;
  }

  bool get isArchived =>
      const {'archived', 'awaiting_admin', 'deleted'}.contains(deletionStatus);

  static int _asInt(dynamic v) {
    if (v is num) return v.toInt();
    return int.tryParse('${v ?? ''}') ?? 0;
  }

  factory SupportUser.fromJson(Map<String, dynamic> j) => SupportUser(
        id: (j['id'] ?? '').toString(),
        firstName: (j['first_name'] ?? '').toString(),
        lastName: (j['last_name'] ?? '').toString(),
        username: (j['username'] ?? '').toString(),
        email: (j['email'] ?? '').toString(),
        phone: (j['phone'] ?? '').toString(),
        countryCode: (j['country_code'] ?? '').toString(),
        kycTier: _asInt(j['kyc_tier']),
        signupStatus: (j['signup_status'] ?? '').toString(),
        emailVerified: j['email_verified'] == true,
        phoneVerified: j['phone_verified'] == true,
        referredByCode: (j['referred_by_code'] ?? '').toString(),
        createdAt: DateTime.tryParse('${j['created_at'] ?? ''}'),
        lastLoginAt: DateTime.tryParse('${j['last_login_at'] ?? ''}'),
        deletionStatus: (j['deletion_status'] ?? '').toString(),
      );
}

/// One page of directory results, mirroring the backend's envelope.
class SupportUserPage {
  final List<SupportUser> users;
  final int total;
  final int page;
  final bool hasMore;

  const SupportUserPage({
    this.users = const [],
    this.total = 0,
    this.page = 1,
    this.hasMore = false,
  });

  factory SupportUserPage.fromJson(Map<String, dynamic> j) {
    final raw = (j['users'] as List?) ?? const [];
    return SupportUserPage(
      users: raw
          .whereType<Map<String, dynamic>>()
          .map(SupportUser.fromJson)
          .toList(),
      total: (j['total'] is num) ? (j['total'] as num).toInt() : 0,
      page: (j['page'] is num) ? (j['page'] as num).toInt() : 1,
      hasMore: j['has_more'] == true,
    );
  }
}
