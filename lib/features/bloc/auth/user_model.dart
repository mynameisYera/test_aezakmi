class UserModel {
  UserModel({
    required this.name,
    required this.email,
    required this.createdAt,
  });

  final String name;
  final String email;
  final Object createdAt;

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'createdAt': createdAt,
    };
  }
}
