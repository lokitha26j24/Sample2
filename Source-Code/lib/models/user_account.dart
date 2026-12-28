class UserAccount {
  const UserAccount({
    required this.id,
    required this.fullName,
    required this.username,
    required this.email,
    required this.phone,
    required this.passwordSalt,
    required this.passwordHash,
    this.createdAt,
  });

  final String id;
  final String fullName;
  final String username;
  final String email;
  final String phone;
  final String passwordSalt;
  final String passwordHash;
  final DateTime? createdAt;

  UserAccount copyWith({
    String? id,
    String? fullName,
    String? username,
    String? email,
    String? phone,
    String? passwordSalt,
    String? passwordHash,
    DateTime? createdAt,
  }) {
    return UserAccount(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      username: username ?? this.username,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      passwordHash: passwordHash ?? this.passwordHash,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'fullName': fullName,
      'username': username,
      'email': email,
      'phone': phone,
      'passwordSalt': passwordSalt,
      'passwordHash': passwordHash,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    final createdAtRaw = json['createdAt'] as String?;
    return UserAccount(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      passwordSalt: json['passwordSalt'] as String,
      passwordHash: json['passwordHash'] as String,
      createdAt: createdAtRaw != null ? DateTime.parse(createdAtRaw) : null,
    );
  }

  Map<String, Object?> toDbMap() {
    return <String, Object?>{
      'id': id,
      'full_name': fullName,
      'username': username,
      'email': email,
      'phone': phone,
      'password_salt': passwordSalt,
      'password_hash': passwordHash,
      'created_at': (createdAt ?? DateTime.now().toUtc()).toIso8601String(),
    };
  }

  factory UserAccount.fromDbMap(Map<String, Object?> map) {
    final createdAtRaw = map['created_at'] as String?;
    return UserAccount(
      id: map['id'] as String,
      fullName: map['full_name'] as String,
      username: map['username'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      passwordSalt: map['password_salt'] as String,
      passwordHash: map['password_hash'] as String,
      createdAt: createdAtRaw != null ? DateTime.parse(createdAtRaw) : null,
    );
  }
}
