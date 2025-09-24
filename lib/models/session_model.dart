class Session {
  String? id;
  String? date;
  String? heureArrivee;
  String? heureDepart;
  bool? validee;
  String? commentairesAdmin;
  Map<String, dynamic>? employe;

  Session({
    this.id,
    this.date,
    this.heureArrivee,
    this.heureDepart,
    this.validee,
    this.commentairesAdmin,
    this.employe,
  });

  factory Session.fromJson(Map<String, dynamic> json) {
    var employeField = json['employe_id'];
    Map<String, dynamic>? employeParsed;

    if (employeField == null) {
      employeParsed = {};
    } else if (employeField is Map<String, dynamic>) {
      employeParsed = employeField;
    } else if (employeField is String) {
      employeParsed = {'_id': employeField};
    } else {
      employeParsed = {};
    }

    return Session(
      id: json['_id'],
      date: json['date'],
      heureArrivee: json['heure_arrivee'],
      heureDepart: json['heure_depart'],
      validee: json['validee'],
      commentairesAdmin: json['commentaires_admin'],
      employe: employeParsed,
    );
  }
}