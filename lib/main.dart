import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'services/api_service.dart';
import 'models/user_model.dart';
import 'screens/login_screen.dart';
import 'screens/employee_dashboard.dart';
import 'screens/admin_dashboard.dart';
import 'screens/profile_screen.dart';
import 'screens/employee_list_screen.dart';
import 'screens/employee_edit_screen.dart';
import 'screens/session_list_screen.dart';
import 'screens/session_validation_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ApiService()),
        ChangeNotifierProvider(create: (_) => User()),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  static const String routeLogin = '/login';
  static const String routeEmployeeDashboard = '/employee_dashboard';
  static const String routeAdminDashboard = '/admin_dashboard';
  static const String routeProfile = '/profile';
  static const String routeEmployees = '/employees';
  static const String routeEmployeeEdit = '/employee_edit';
  static const String routeSessions = '/sessions';
  static const String routeSessionValidation = '/session_validation';
  static const String routeReport = '/report';

  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestion Employés',
      theme: appTheme,
      debugShowCheckedModeBanner: false,
      initialRoute: routeLogin,
      routes: {
        routeLogin: (context) => LoginScreen(),
        routeEmployeeDashboard: (context) => EmployeeDashboard(),
        routeAdminDashboard: (context) => AdminDashboard(),
        routeProfile: (context) => ProfileScreen(),
        routeEmployees: (context) => EmployeeListScreen(),
        routeEmployeeEdit: (context) => EmployeeEditScreen(),
        routeSessions: (context) => SessionListScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == routeEmployeeEdit) {
          final args = settings.arguments as Map<String, dynamic>?;
          return MaterialPageRoute(
              builder: (context) => EmployeeEditScreen(user: args?['user']));
        }
        if (settings.name == routeSessionValidation) {
          final args = settings.arguments as Map<String, dynamic>?;
          return MaterialPageRoute(
              builder: (context) => SessionValidationScreen(session: args!['session']));
        }
        return null;
      },
    );
  }
}