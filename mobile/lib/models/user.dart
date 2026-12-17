class User {
  const User({required this.id, required this.name, required this.email});

  final String id;
  final String name;
  final String email;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: normalizeId(json['_id'] ?? json['id']),
      name: json['name'] as String? ?? '',
      email: (json['email'] as String? ?? '').trim(),
    );
  }

  /// True if this user is the signed-in account (id or email).
  bool isSameAs(User? other) {
    if (other == null) return false;
    if (id.isNotEmpty && other.id.isNotEmpty && id == other.id) return true;
    if (email.isNotEmpty &&
        other.email.isNotEmpty &&
        email.toLowerCase() == other.email.toLowerCase()) {
      return true;
    }
    return false;
  }

  Map<String, dynamic> toJson() => {'_id': id, 'name': name, 'email': email};

  static String normalizeId(dynamic raw) {
    if (raw == null) return '';
    if (raw is String) return raw.trim();
    if (raw is Map) {
      return normalizeId(raw['_id'] ?? raw[r'$oid'] ?? raw['oid'] ?? raw['id']);
    }
    return raw.toString().trim();
  }

  @override
  String toString() => 'User(id: $id, name: $name, email: $email)';
}
