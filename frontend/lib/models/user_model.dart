class AppUser {
  final int id;
  final String mobileNumber;
  final String? email;
  final String? fullName;
  final String preferredLanguage;
  final List<String> roles;

  AppUser({
    required this.id,
    required this.mobileNumber,
    this.email,
    this.fullName,
    this.preferredLanguage = 'en',
    this.roles = const [],
  });

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'],
        mobileNumber: json['mobile_number'] ?? '',
        email: json['email'],
        fullName: json['full_name'],
        preferredLanguage: json['preferred_language'] ?? 'en',
        roles: List<String>.from(json['roles'] ?? []),
      );

  String get primaryRole => roles.isNotEmpty ? roles.first : 'job_seeker';
}
