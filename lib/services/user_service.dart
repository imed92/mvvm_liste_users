// lib/services/user_service.dart
import '../models/user.dart';

class UserService {
  Future<List<User>> getUsers() async {
    // Simule un appel API
    await Future.delayed(Duration(seconds: 2));
    return [
      User(id: '1', name: 'Alice', email: 'alice@example.com'),
      User(id: '2', name: 'Bob', email: 'bob@example.com'),
      User(id: '3', name: 'Charlie', email: 'charlie@example.com'),
    ];
  }

  Future<User> createUser(String name, String email) async {
    await Future.delayed(Duration(seconds: 1));
    return User(
      id: DateTime.now().toString(),
      name: name,
      email: email,
    );
  }
}
