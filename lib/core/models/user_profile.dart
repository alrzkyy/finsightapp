class UserProfile {
  final String id;
  final String email;
  final String username;
  final String? avatarUrl;

  UserProfile({
    required this.id,
    required this.email,
    required this.username,
    this.avatarUrl,
  });

  Map<String, dynamic> toMap() {
    return {'id': id, 'username': username, 'avatar_url': avatarUrl};
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] ?? '',
      email: '', // Email not in profiles table
      username: map['username'] ?? '',
      avatarUrl: map['avatar_url'],
    );
  }

  UserProfile copyWith({
    String? id,
    String? email,
    String? username,
    String? avatarUrl,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: email ?? this.email,
      username: username ?? this.username,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
