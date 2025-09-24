import 'package:flutter/material.dart';
import '../theme.dart';
import '../main.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard Admin'),
        actions: [
          IconButton(
            icon: Icon(Icons.account_circle, color: AppColors.accent),
            onPressed: () {
              Navigator.pushNamed(context, MyApp.routeProfile);
            },
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(24), //
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'WELCOME, to IBK Softworks COMPANY',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            SizedBox(height: 100),
            _DashboardButton(
              icon: Icons.people,
              label: 'Employés',
              color: AppColors.primary,
              onTap: () {
                Navigator.pushNamed(context, MyApp.routeEmployees);
              },
            ),
            SizedBox(height: 54),
            _DashboardButton(
              icon: Icons.access_time,
              label: 'Sessions',
              color: AppColors.accent,
              onTap: () {
                Navigator.pushNamed(context, MyApp.routeSessions);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _DashboardButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity, //
      height: 100,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        elevation: 3,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, color: color, size: 36),
                SizedBox(width: 16),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: color,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
