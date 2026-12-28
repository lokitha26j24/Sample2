class UserAccount {
  const UserAccount({
    required this.id,
    required this.fullName,
    required this.username,
    required this.email,
    required this.phone,
    required this.passwordHash,
  });

  final String id;
  final String fullName;
  final String username;
  final String email;
  final String phone;
  final String passwordHash;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'fullName': fullName,
      'username': username,
      'email': email,
      'phone': phone,
      'passwordHash': passwordHash,
    };
  }

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      passwordHash: json['passwordHash'] as String,
    );
  }
}
