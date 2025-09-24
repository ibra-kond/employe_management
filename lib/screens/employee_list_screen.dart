import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/user_model.dart';
import '../theme.dart';
import '../main.dart';

class EmployeeListScreen extends StatefulWidget {
  const EmployeeListScreen({super.key});

  @override
  State<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  List<User> users = [];
  bool loading = false;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final api = Provider.of<ApiService>(context, listen: false);
      users = await api.fetchEmployees();
      if (users.isEmpty) error = "Aucun utilisateur trouvé.";
    } catch (e) {
      error = "Erreur de chargement : ${e.toString()}";
    }
    setState(() {
      loading = false;
    });
  }

  Future<void> _deleteUser(String userId) async {
    final api = Provider.of<ApiService>(context, listen: false);
    bool ok = await api.deleteEmployee(userId);
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Utilisateur supprimé")),
      );
      _loadUsers();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur lors de la suppression"), backgroundColor: Colors.red),
      );
    }
  }

  void _confirmDelete(String userId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Confirmer la suppression'),
        content: Text('Voulez-vous vraiment supprimer cet utilisateur ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Annuler')),
          TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _deleteUser(userId);
              },
              child: Text('Supprimer', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Liste des utilisateurs')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.accent,
        child: Icon(Icons.add),
        onPressed: () {
          Navigator.pushNamed(context, MyApp.routeEmployeeEdit, arguments: {'user': null})
              .then((_) => _loadUsers());
        },
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadUsers,
        child: error != null
            ? ListView(
          children: [
            Padding(
              padding: const EdgeInsets.all(32.0),
              child: Center(child: Text(error!, style: TextStyle(color: Colors.red))),
            ),
          ],
        )
            : users.isEmpty
            ? ListView(
          children: [
            Padding(
              padding: const EdgeInsets.all(32.0),
              child: Center(child: Text("Aucun utilisateur trouvé.")),
            ),
          ],
        )
            : ListView.builder(
          itemCount: users.length,
          itemBuilder: (ctx, i) {
            final user = users[i];
            return Card(
              margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                leading: Icon(
                  user.role == 'admin' ? Icons.admin_panel_settings : Icons.person,
                  color: AppColors.primary,
                ),
                title: Text('${user.nom} ${user.prenom}'),
                subtitle: Text('${user.email} | ${user.poste} | Rôle: ${user.role}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit, color: Colors.blue),
                      onPressed: () {
                        Navigator.pushNamed(context, MyApp.routeEmployeeEdit,
                            arguments: {'user': user})
                            .then((_) => _loadUsers());
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _confirmDelete(user.id!),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
