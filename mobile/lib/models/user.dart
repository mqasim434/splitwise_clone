class User {
  const User({required this.id, required this.name, required this.email});

  final String id;
  final String name;
  final String email;

  factory User.fromJson(Map<String, dynamic> json) {
    final rawId = json['_id'] ?? json['id'];
    return User(
      id: rawId?.toString() ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'_id': id, 'name': name, 'email': email};

  @override
  String toString() => 'User(id: $id, name: $name, email: $email)';
}
