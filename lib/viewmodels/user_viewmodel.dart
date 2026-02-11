// lib/viewmodels/user_viewmodel.dart
import '../models/user.dart';
import '../services/user_service.dart';

/// ViewModel qui ne dépend PAS de Flutter
/// Peut être testé facilement sans framework
class UserViewModel {
  final UserService _userService;

  // État
  List<User> users = [];
  bool isLoading = false;
  String? error;

  UserViewModel(this._userService);

  /// Charge les utilisateurs
  /// Retourne true si succès, false si erreur
  Future<bool> fetchUsers() async {
    isLoading = true;
    error = null;

    try {
      users = await _userService.getUsers();
      isLoading = false;
      return true;
    } catch (e) {
      error = e.toString();
      isLoading = false;
      return false;
    }
  }

  /// Ajoute un utilisateur
  Future<bool> addUser(String name, String email) async {
    try {
      final user = await _userService.createUser(name, email);
      users.add(user);
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    }
  }

  /// Supprime un utilisateur
  void removeUser(String id) {
    users.removeWhere((user) => user.id == id);
  }
}
