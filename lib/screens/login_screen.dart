import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../main.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLoading = false;
  String? errorMsg;

  @override
  Widget build(BuildContext context) {
    final apiService = Provider.of<ApiService>(context);
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.people_alt, size: 72, color: AppColors.primary),
              SizedBox(height: 16),
              Text(
                'Connexion',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              SizedBox(height: 8),
              if (errorMsg != null)
                Text(errorMsg!, style: TextStyle(color: Colors.red)),
              SizedBox(height: 8),
              TextField(
                controller: emailController,
                decoration: InputDecoration(labelText: 'Email'),
              ),
              SizedBox(height: 12),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(labelText: 'Mot de passe'),
              ),
              SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                    setState(() {
                      isLoading = true;
                      errorMsg = null;
                    });
                    bool ok = await apiService.login(
                        emailController.text, passwordController.text);
                    setState(() {
                      isLoading = false;
                    });
                    if (ok) {
                      if (apiService.currentUser?.role == 'admin') {
                        Navigator.pushReplacementNamed(
                            context, MyApp.routeAdminDashboard);
                      } else {
                        Navigator.pushReplacementNamed(
                            context, MyApp.routeEmployeeDashboard);
                      }
                    } else {
                      setState(() {
                        errorMsg = "Identifiants invalides";
                      });
                    }
                  },
                  child: isLoading
                      ? CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2)
                      : Text('Se connecter'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}