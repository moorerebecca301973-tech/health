import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'user.dart';

class AuthService {
  static const _currentUserKey = 'currentUser';
  static const _usersKey = 'users';

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey) != null;
  }

  Future<User?> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getStringList(_usersKey) ?? [];
    final users = usersJson.map((u) => User.fromJson(jsonDecode(u))).toList();

    try {
      final user = users.firstWhere((u) => u.email == email && u.password == password);
      await prefs.setString(_currentUserKey, user.userId);
      return user;
    } catch (e) {
      return null;
    }
  }

  Future<User> signUp(User user) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getStringList(_usersKey) ?? [];
    usersJson.add(jsonEncode(user.toJson()));
    await prefs.setStringList(_usersKey, usersJson);
    await prefs.setString(_currentUserKey, user.userId);
    return user;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  // For testing purposes: add a mock user
  Future<void> addMockUser() async {
    final user = User(
      userId: '1',
      email: 'tester@healthapp.com',
      password: 'SecurePass123',
      name: 'Health Tester',
      dateOfBirth: DateTime(1990, 1, 1),
    );
    await signUp(user);
    await logout(); // Log out after adding the mock user so the user has to log in
  }
}
