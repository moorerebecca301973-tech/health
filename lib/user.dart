class User {
  final String userId;
  final String email;
  final String password; // (In a real app, this would be hashed!)
  final String name;
  final DateTime dateOfBirth;

  User({
    required this.userId,
    required this.email,
    required this.password,
    required this.name,
    required this.dateOfBirth,
  });

  // Convert User object to a Map for storage (shared_preferences)
  Map<String, dynamic> toJson() => {
        'userId': userId,
        'email': email,
        'password': password,
        'name': name,
        'dateOfBirth': dateOfBirth.toIso8601String(),
      };

  // Create User object from a stored Map
  factory User.fromJson(Map<String, dynamic> json) => User(
        userId: json['userId'],
        email: json['email'],
        password: json['password'],
        name: json['name'],
        dateOfBirth: DateTime.parse(json['dateOfBirth']),
      );
}
