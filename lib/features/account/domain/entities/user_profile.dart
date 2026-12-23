/// The shopper profile stored locally on the device.
class UserProfile {
  const UserProfile({
    required this.name,
    this.email = '',
    this.phone = '',
    this.avatarPath = '',
    this.passwordHash = '',
  });

  final String name;
  final String email;
  final String phone;
  final String avatarPath;
  final String passwordHash;

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? avatarPath,
    String? passwordHash,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarPath: avatarPath ?? this.avatarPath,
      passwordHash: passwordHash ?? this.passwordHash,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'email': email,
        'phone': phone,
        'avatarPath': avatarPath,
        'passwordHash': passwordHash,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: '${json['name'] ?? ''}',
        email: '${json['email'] ?? ''}',
        phone: '${json['phone'] ?? ''}',
        avatarPath: '${json['avatarPath'] ?? ''}',
        passwordHash: '${json['passwordHash'] ?? ''}',
      );
}
