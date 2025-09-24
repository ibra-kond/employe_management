import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/session_model.dart';
import '../theme.dart';
import '../main.dart';

class SessionListScreen extends StatefulWidget {
  const SessionListScreen({super.key});

  @override
  State<SessionListScreen> createState() => _SessionListScreenState();
}

class _SessionListScreenState extends State<SessionListScreen> {
  List<Session> sessions = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() => loading = true);
    final api = Provider.of<ApiService>(context, listen: false);
    sessions = await api.fetchSessions();
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sessions')),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: sessions.length,
        itemBuilder: (ctx, i) {
          final s = sessions[i];
          return Card(
            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              title: Text('${s.date?.substring(0, 10)}'),
              subtitle: Text('Employé: ${s.employe?['nom'] ?? ''} ${s.employe?['prenom'] ?? ''}'),
              trailing: s.validee == true
                  ? Icon(Icons.check_circle, color: Colors.green)
                  : Icon(Icons.hourglass_empty, color: AppColors.primary),
              onTap: () {
                Navigator.pushNamed(context, MyApp.routeSessionValidation, arguments: {'session': s});
              },
            ),
          );
        },
      ),
    );
  }
}