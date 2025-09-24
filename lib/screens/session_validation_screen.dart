import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/session_model.dart';
import '../services/api_service.dart';
import '../theme.dart';

class SessionValidationScreen extends StatefulWidget {
  final Session session;

  const SessionValidationScreen({super.key, required this.session});

  @override
  State<SessionValidationScreen> createState() => _SessionValidationScreenState();
}

class _SessionValidationScreenState extends State<SessionValidationScreen> {
  bool validee = false;
  TextEditingController commentairesController = TextEditingController();
  bool loading = false;

  @override
  void initState() {
    super.initState();
    validee = widget.session.validee ?? false;
    commentairesController.text = widget.session.commentairesAdmin ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final api = Provider.of<ApiService>(context, listen: false);
    final s = widget.session;
    return Scaffold(
      appBar: AppBar(title: Text('Validation Session')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Employé: ${s.employe?['nom'] ?? ''} ${s.employe?['prenom'] ?? ''}', style: Theme.of(context).textTheme.bodyMedium),
            SizedBox(height: 8),
            Text('Date: ${s.date?.substring(0, 10)}', style: Theme.of(context).textTheme.bodyMedium),
            SizedBox(height: 8),
            Text('Arrivée: ${s.heureArrivee ?? "-"}', style: Theme.of(context).textTheme.bodyMedium),
            SizedBox(height: 8),
            Text('Départ: ${s.heureDepart ?? "-"}', style: Theme.of(context).textTheme.bodyMedium),
            SizedBox(height: 16),
            SwitchListTile(
              title: Text('Session validée'),
              value: validee,
              onChanged: (v) => setState(() => validee = v),
              activeColor: AppColors.accent,
            ),
            SizedBox(height: 12),
            TextField(
              controller: commentairesController,
              decoration: InputDecoration(labelText: 'Commentaires admin'),
              maxLines: 2,
            ),
            SizedBox(height: 24),
            ElevatedButton.icon(
              icon: Icon(Icons.check),
              label: Text('Valider'),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
              onPressed: loading
                  ? null
                  : () async {
                setState(() => loading = true);
                bool ok = await api.validateSession(
                  s.id!,
                  validee,
                  commentairesController.text,
                );
                setState(() => loading = false);
                if (ok) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Session validée !'), backgroundColor: AppColors.accent),
                  );
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erreur !'), backgroundColor: Colors.red),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}