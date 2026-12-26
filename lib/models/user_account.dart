class UserAccount {
  const UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
    required this.passwordHash,
    required this.salt,
    required this.createdAt,
    this.isVerified = false,
  });

  final String id;
  final String name;
  final String email;
  final String mobile;
  final String passwordHash;
  final String salt;
  final DateTime createdAt;
  final bool isVerified;

  UserAccount copyWith({
    String? name,
    String? mobile,
    String? passwordHash,
    String? salt,
    bool? isVerified,
  }) {
    return UserAccount(
      id: id,
      name: name ?? this.name,
      email: email,
      mobile: mobile ?? this.mobile,
      passwordHash: passwordHash ?? this.passwordHash,
      salt: salt ?? this.salt,
      createdAt: createdAt,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}
