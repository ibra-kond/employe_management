import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/session_model.dart';
import '../theme.dart';

class EmployeeDashboard extends StatefulWidget {
  const EmployeeDashboard({super.key});

  @override
  State<EmployeeDashboard> createState() => _EmployeeDashboardState();
}

class _EmployeeDashboardState extends State<EmployeeDashboard> {
  List<Session> sessions = [];
  bool loading = false;
  String? error;
  DateTime? selectedDate;
  TimeOfDay? selectedArrivee;
  TimeOfDay? selectedDepart;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final api = Provider.of<ApiService>(context, listen: false);
      sessions = await api.fetchMySessions();
      if (sessions.isEmpty) error = "Aucune session trouvée.";
    } catch (e) {
      error = "Erreur de chargement : ${e.toString()}";
    }
    setState(() {
      loading = false;
    });
  }

  Future<void> pointageArrivee() async {
    final api = Provider.of<ApiService>(context, listen: false);
    String date = selectedDate != null
        ? selectedDate!.toIso8601String().substring(0, 10)
        : DateTime.now().toIso8601String().substring(0, 10);
    String heureArrivee = selectedArrivee != null
        ? selectedArrivee!.format(context)
        : TimeOfDay.now().format(context);
    bool ok = await api.pointageArrivee(date, heureArrivee);
    if (ok) {
      _loadSessions();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Arrivée marquée !!"),
        backgroundColor: AppColors.accent,
      ));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Erreur pointage arrivée"),
        backgroundColor: Colors.red,
      ));
    }
  }

  Future<void> pointageDepart(String sessionId) async {
    final api = Provider.of<ApiService>(context, listen: false);
    String heureDepart = selectedDepart != null
        ? selectedDepart!.format(context)
        : TimeOfDay.now().format(context);
    bool ok = await api.pointageDepart(sessionId, heureDepart);
    if (ok) {
      _loadSessions();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Départ marqué !!"),
        backgroundColor: AppColors.accent,
      ));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Erreur marquage départ"),
        backgroundColor: Colors.red,
      ));
    }
  }

  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: AppColors.primary)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  Future<void> _selectArrivee() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedArrivee ?? TimeOfDay.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: AppColors.primary)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => selectedArrivee = picked);
  }

  Future<void> _selectDepart() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedDepart ?? TimeOfDay.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: AppColors.primary)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => selectedDepart = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard Employe'),
        actions: [
          IconButton(
            icon: Icon(Icons.account_circle, color: AppColors.accent),
            onPressed: () {
              Navigator.pushNamed(context, '/profile');
            },
          ),
        ],
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadSessions,
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            Card(
              color: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SVP! Marquez votre arrivé',
                        style: Theme.of(context).textTheme.headlineMedium),
                    SizedBox(height: 8),
                    ListTile(
                      title: Text(selectedDate == null
                          ? 'Choisir la date'
                          : 'Date: ${selectedDate!.toIso8601String().substring(0, 10)}'),
                      leading:
                      Icon(Icons.calendar_today, color: AppColors.primary),
                      onTap: _selectDate,
                    ),
                    SizedBox(height: 8),
                    ListTile(
                      title: Text(selectedArrivee == null
                          ? 'Choisir l\'heure d\'arrivée'
                          : 'Arrivée: ${selectedArrivee!.format(context)}'),
                      leading:
                      Icon(Icons.access_time, color: AppColors.primary),
                      onTap: _selectArrivee,
                    ),
                    SizedBox(height: 12),
                    ElevatedButton.icon(
                      icon: Icon(Icons.login),
                      label: Text('Marquer arrivée'),
                      onPressed: pointageArrivee,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24),
            Text('Mes sessions récentes',
                style: Theme.of(context).textTheme.headlineMedium),
            SizedBox(height: 8),
            if (error != null)
              Center(
                  child: Text(error!,
                      style: TextStyle(color: Colors.red))),
            if (sessions.isNotEmpty)
              ...sessions.map((s) => Card(
                margin: EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  title: Text('${s.date?.substring(0, 10)}'),
                  subtitle: Text(
                      'Arrivée: ${s.heureArrivee ?? "-"} | Départ: ${s.heureDepart ?? "-"}'),
                  trailing: s.heureArrivee != null && s.heureDepart == null
                      ? ElevatedButton.icon(
                    icon: Icon(Icons.logout, color: Colors.white),
                    label: Text('Marquer départ'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary),
                    onPressed: () async {
                      await _selectDepart();
                      if (selectedDepart != null) {
                        await pointageDepart(s.id!);
                      }
                    },
                  )
                      : s.validee == true
                      ? Icon(Icons.check_circle, color: Colors.green)
                      : Icon(Icons.hourglass_empty,
                      color: AppColors.primary),
                ),
              ))//.toList(),
          ],
        ),
      ),
    );
  }
}