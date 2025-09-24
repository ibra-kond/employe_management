import 'package:flutter/material.dart';

class User extends ChangeNotifier {
  String? id;
  String? nom;
  String? prenom;
  String? email;
  String? poste;
  String? role;
  String? dateCreation;

  User({
    this.id,
    this.nom,
    this.prenom,
    this.email,
    this.poste,
    this.role,
    this.dateCreation,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'],
      nom: json['nom'],
      prenom: json['prenom'],
      email: json['email'],
      poste: json['poste'],
      role: json['role'],
      dateCreation: json['date_creation'],
    );
  }

  void logout() {
    id = null;
    nom = null;
    prenom = null;
    email = null;
    poste = null;
    role = null;
    dateCreation = null;
    notifyListeners();
  }
}