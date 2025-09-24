import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../theme.dart';

class EmployeeEditScreen extends StatefulWidget {
  final User? user;

  const EmployeeEditScreen({super.key, this.user});

  @override
  State<EmployeeEditScreen> createState() => _EmployeeEditScreenState();
}

class _EmployeeEditScreenState extends State<EmployeeEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController nomController;
  late TextEditingController prenomController;
  late TextEditingController emailController;
  late TextEditingController posteController;
  late TextEditingController passwordController;
  String role = 'employe';
  bool loading = false;

  @override
  void initState() {
    super.initState();
    nomController = TextEditingController(text: widget.user?.nom ?? '');
    prenomController = TextEditingController(text: widget.user?.prenom ?? '');
    emailController = TextEditingController(text: widget.user?.email ?? '');
    posteController = TextEditingController(text: widget.user?.poste ?? '');
    passwordController = TextEditingController();
    role = widget.user?.role ?? 'employe';
  }

  @override
  Widget build(BuildContext context) {
    final api = Provider.of<ApiService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.user == null ? 'Créer un employé' : 'Modifier employé'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nomController,
                decoration: InputDecoration(labelText: 'Nom'),
                validator: (v) => v == null || v.isEmpty ? 'Champ requis' : null,
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: prenomController,
                decoration: InputDecoration(labelText: 'Prénom'),
                validator: (v) => v == null || v.isEmpty ? 'Champ requis' : null,
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: emailController,
                decoration: InputDecoration(labelText: 'Email'),
                validator: (v) => v == null || v.isEmpty ? 'Champ requis' : null,
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: posteController,
                decoration: InputDecoration(labelText: 'Poste'),
              ),
              SizedBox(height: 12),
              if (widget.user == null)
                TextFormField(
                  controller: passwordController,
                  decoration: InputDecoration(labelText: 'Mot de passe'),
                  obscureText: true,
                  validator: (v) => v == null || v.isEmpty ? 'Champ requis' : null,
                ),
              SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: role,
                decoration: InputDecoration(labelText: 'Rôle'),
                items: [
                  DropdownMenuItem(value: 'employe', child: Text('Employé')),
                  DropdownMenuItem(value: 'admin', child: Text('Admin')),
                ],
                onChanged: (v) => setState(() => role = v ?? 'employe'),
              ),
              SizedBox(height: 24),
              ElevatedButton.icon(
                icon: Icon(Icons.save),
                label: Text(widget.user == null ? 'Créer' : 'Sauvegarder'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
                onPressed: loading
                    ? null
                    : () async {
                  if (_formKey.currentState!.validate()) {
                    setState(() => loading = true);
                    final data = {
                      'nom': nomController.text,
                      'prenom': prenomController.text,
                      'email': emailController.text,
                      'poste': posteController.text,
                      'role': role,
                    };
                    bool ok;
                    if (widget.user == null) {
                      data['mot_de_passe'] = passwordController.text;
                      ok = await api.register(data);
                    } else {
                      ok = await api.updateEmployee(widget.user!.id!, data);
                    }
                    setState(() => loading = false);
                    if (ok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Enregistré !'), backgroundColor: AppColors.accent),
                      );
                      Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Erreur !'), backgroundColor: Colors.red),
                      );
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}