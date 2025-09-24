import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../main.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final api = Provider.of<ApiService>(context);
    final user = api.currentUser;
    return Scaffold(
      appBar: AppBar(title: Text('Mon Profil')),
      body: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nom: ${user?.nom ?? ""}', style: Theme.of(context).textTheme.bodyMedium),
            SizedBox(height: 8),
            Text('Prénom: ${user?.prenom ?? ""}', style: Theme.of(context).textTheme.bodyMedium),
            SizedBox(height: 8),
            Text('Email: ${user?.email ?? ""}', style: Theme.of(context).textTheme.bodyMedium),
            SizedBox(height: 8),
            Text('Poste: ${user?.poste ?? ""}', style: Theme.of(context).textTheme.bodyMedium),
            SizedBox(height: 8),
            Text('Rôle: ${user?.role ?? ""}', style: Theme.of(context).textTheme.bodyMedium),
            SizedBox(height: 24),
            ElevatedButton.icon(
              icon: Icon(Icons.logout),
              label: Text('Déconnexion'),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
              onPressed: () {
                api.currentUser?.logout();
                Navigator.pushNamedAndRemoveUntil(context, MyApp.routeLogin, (_) => false);
              },
            ),
          ],
        ),
      ),
    );
  }
}