import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../models/session_model.dart';

class ApiService extends ChangeNotifier {
  static const String baseUrl = "http://192.168.11.169:3000"; //

  String? _token;
  User? currentUser;

  String? get token => _token;

  // LOGIN
  Future<bool> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'mot_de_passe': password}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _token = data['token'];
      currentUser = User.fromJson(data['user']);
      notifyListeners();
      return true;
    }
    return false;
  }

  // REGISTER (admin)
  Future<bool> register(Map<String, dynamic> userData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      },
      body: jsonEncode(userData),
    );
    return response.statusCode == 201;
  }

  // FETCH CURRENT USER
  Future<User?> fetchMe() async {
    if (_token == null) return null;
    final response = await http.get(
      Uri.parse('$baseUrl/employes'),
      headers: {'Authorization': 'Bearer $_token'},
    );
    if (response.statusCode == 200) {
      currentUser = User.fromJson(jsonDecode(response.body));
      notifyListeners();
      return currentUser;
    }
    return null;
  }

  // HISTORIQUE SESSIONS (employé)
  Future<List<Session>> fetchMySessions() async {
    if (_token == null) return [];
    final response = await http.get(
      Uri.parse('$baseUrl/sessions/me'),
      headers: {'Authorization': 'Bearer $_token'},
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is List) {
        return data
            .map((s) => s is Map<String, dynamic> ? Session.fromJson(s) : null)
            .where((s) => s != null)
            .cast<Session>()
            .toList();
      }
      return [];
    }
    return [];
  }
  // POINTAGE ARRIVEE (employé)
  Future<bool> pointageArrivee(String date, String heureArrivee) async {
    final response = await http.post(
      Uri.parse('$baseUrl/sessions'),
      headers: {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      },
      body: jsonEncode({'date': date, 'heure_arrivee': heureArrivee}),
    );
    return response.statusCode == 201;
  }

  // POINTAGE DEPART (employé)
  Future<bool> pointageDepart(String sessionId, String heureDepart) async {
    final response = await http.put(
      Uri.parse('$baseUrl/sessions/$sessionId/depart'),
      headers: {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      },
      body: jsonEncode({'heure_depart': heureDepart}),
    );
    return response.statusCode == 200;
  }

  // LISTE DES EMPLOYES (admin)
  Future<List<User>> fetchEmployees() async {
    final response = await http.get(
      Uri.parse('$baseUrl/employes'),
      headers: {
        if (_token != null) 'Authorization': 'Bearer $_token',
      },
    );
    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map<User>((u) => User.fromJson(u)).toList();
    }
    return [];
  }

  // LISTE SESSIONS (admin)
  Future<List<Session>> fetchSessions() async {
    final response = await http.get(
      Uri.parse('$baseUrl/sessions'),
      headers: {
        if (_token != null) 'Authorization': 'Bearer $_token',
      },
    );
    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map<Session>((s) => Session.fromJson(s)).toList();
    }
    return [];
  }

  // VALIDATION SESSION (admin)
  Future<bool> validateSession(String sessionId, bool validee, String commentairesAdmin) async {
    final response = await http.put(
      Uri.parse('$baseUrl/sessions/$sessionId/validation'),
      headers: {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      },
      body: jsonEncode({'validee': validee, 'commentaires_admin': commentairesAdmin}),
    );
    return response.statusCode == 200;
  }

  // UPDATE EMPLOYEE (admin)
  Future<bool> updateEmployee(String userId, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl/employes/$userId'),
      headers: {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      },
      body: jsonEncode(data),
    );
    print('Update status: ${response.statusCode}');
    print('Update response body: ${response.body}');
    return response.statusCode == 200;
  }

  // DELETE EMPLOYEE (admin)
  Future<bool> deleteEmployee(String userId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/employes/$userId'),
      headers: {
        if (_token != null) 'Authorization': 'Bearer $_token',
      },
    );
    return response.statusCode == 200;
  }
}