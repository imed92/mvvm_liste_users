// lib/views/user_screen.dart
import 'package:flutter/material.dart';
import '../viewmodels/user_viewmodel.dart';
import '../services/user_service.dart';

class UserScreen extends StatefulWidget {
  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  // ViewModel créé et géré par le State
  late final UserViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    // Initialisation du ViewModel
    _viewModel = UserViewModel(UserService());
    // Charge les données au démarrage
    _loadUsers();
  }

  /// Charge les utilisateurs et met à jour l'UI
  Future<void> _loadUsers() async {
    final success = await _viewModel.fetchUsers();
    // setState() déclenche la reconstruction du widget
    setState(() {});

    if (!success && _viewModel.error != null) {
      _showError(_viewModel.error!);
    }
  }

  /// Ajoute un utilisateur
  Future<void> _addUser() async {
    final name = 'User ${_viewModel.users.length + 1}';
    final email = 'user${_viewModel.users.length + 1}@example.com';

    final success = await _viewModel.addUser(name, email);
    setState(() {}); // Met à jour l'UI

    if (success) {
      _showMessage('Utilisateur ajouté !');
    } else {
      _showError(_viewModel.error ?? 'Erreur inconnue');
    }
  }

  /// Supprime un utilisateur
  void _removeUser(String id) {
    _viewModel.removeUser(id);
    setState(() {}); // Met à jour l'UI
    _showMessage('Utilisateur supprimé');
  }

  /// Affiche un message d'erreur
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  /// Affiche un message de succès
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Utilisateurs'),
        actions: [
          // Badge avec le nombre d'utilisateurs
          Center(
            child: Padding(
              padding: EdgeInsets.only(right: 16),
              child: Chip(
                label: Text('${_viewModel.users.length}'),
                backgroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'add',
            onPressed: _addUser,
            child: Icon(Icons.add),
            tooltip: 'Ajouter un utilisateur',
          ),
          SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'refresh',
            onPressed: _loadUsers,
            child: Icon(Icons.refresh),
            tooltip: 'Rafraîchir',
          ),
        ],
      ),
    );
  }

  /// Construit le corps de la page selon l'état
  Widget _buildBody() {
    // État de chargement
    if (_viewModel.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Chargement...'),
          ],
        ),
      );
    }

    // État d'erreur
    if (_viewModel.error != null && _viewModel.users.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red),
            SizedBox(height: 16),
            Text(
              'Erreur: ${_viewModel.error}',
              style: TextStyle(color: Colors.red),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadUsers,
              child: Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    // Liste vide
    if (_viewModel.users.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Aucun utilisateur'),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _addUser,
              child: Text('Ajouter le premier'),
            ),
          ],
        ),
      );
    }

    // Liste des utilisateurs
    return RefreshIndicator(
      onRefresh: _loadUsers,
      child: ListView.builder(
        itemCount: _viewModel.users.length,
        itemBuilder: (context, index) {
          final user = _viewModel.users[index];
          return Card(
            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              leading: CircleAvatar(
                child: Text(user.name[0]),
              ),
              title: Text(user.name),
              subtitle: Text(user.email),
              trailing: IconButton(
                icon: Icon(Icons.delete, color: Colors.red),
                onPressed: () => _removeUser(user.id),
              ),
            ),
          );
        },
      ),
    );
  }
}
