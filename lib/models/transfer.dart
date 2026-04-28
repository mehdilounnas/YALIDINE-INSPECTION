class Transfer {
  final int? id;
  final int vehicleId;
  final String fromAgence;
  final String fromWilaya;
  final String toAgence;
  final String toWilaya;
  final String toFiliale;
  final String? motif;
  final DateTime date;

  Transfer({
    this.id,
    required this.vehicleId,
    required this.fromAgence,
    required this.fromWilaya,
    required this.toAgence,
    required this.toWilaya,
    required this.toFiliale,
    this.motif,
    DateTime? date,
  }) : date = date ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'vehicleId': vehicleId,
        'fromAgence': fromAgence,
        'fromWilaya': fromWilaya,
        'toAgence': toAgence,
        'toWilaya': toWilaya,
        'toFiliale': toFiliale,
        'motif': motif,
        'date': date.toIso8601String(),
      };

  factory Transfer.fromMap(Map<String, dynamic> m) => Transfer(
        id: m['id'],
        vehicleId: m['vehicleId'],
        fromAgence: m['fromAgence'] ?? '',
        fromWilaya: m['fromWilaya'] ?? '',
        toAgence: m['toAgence'] ?? '',
        toWilaya: m['toWilaya'] ?? '',
        toFiliale: m['toFiliale'] ?? '',
        motif: m['motif'],
        date: m['date'] != null ? DateTime.parse(m['date']) : DateTime.now(),
      );
}

class Agence {
  final String nom;
  final String wilaya;
  final String commune;
  final String adresse;
  final String filiale;
  const Agence({required this.nom, required this.wilaya, required this.commune, required this.adresse, required this.filiale});
}

const List<Agence> agences = [
  Agence(nom: 'Agence Aïn Benian', wilaya: 'Alger', commune: 'Aïn Benian', adresse: '19 Route Al-Jamilah', filiale: 'Guepex'),
  Agence(nom: 'Agence Sacré-Cœur', wilaya: 'Alger', commune: 'Alger Centre', adresse: '116 Didouche Mourad', filiale: 'Guepex'),
  Agence(nom: 'Agence Bab El Oued', wilaya: 'Alger', commune: 'Bab El Oued', adresse: '107 Rue Colonel Lotfi', filiale: 'Guepex'),
  Agence(nom: 'Agence Bab Ezzouar', wilaya: 'Alger', commune: 'KAIDI', adresse: '', filiale: 'Yalidine'),
  Agence(nom: 'Agence Baraki', wilaya: 'Alger', commune: 'Baraki', adresse: 'Route de Larbâa', filiale: 'Guepex'),
  Agence(nom: 'Agence Birmouradrais', wilaya: 'Alger', commune: 'Bir Mourad Raïs', adresse: '', filiale: 'Easy & Speed'),
  Agence(nom: 'Agence Birkhadem', wilaya: 'Alger', commune: 'Birkhadem', adresse: '', filiale: 'SpeedMail'),
  Agence(nom: 'Agence Blida', wilaya: 'Blida', commune: 'Blida', adresse: '', filiale: 'Guepex'),
  Agence(nom: 'Agence Constantine', wilaya: 'Constantine', commune: 'Constantine', adresse: '', filiale: 'Yalidine'),
  Agence(nom: 'Agence Oran', wilaya: 'Oran', commune: 'Oran', adresse: '', filiale: 'Guepex'),
  Agence(nom: 'Agence Sétif', wilaya: 'Sétif', commune: 'Sétif', adresse: '', filiale: 'SpeedMail'),
  Agence(nom: 'Agence Annaba', wilaya: 'Annaba', commune: 'Annaba', adresse: '', filiale: 'WeCan Services'),
  Agence(nom: 'Agence Batna', wilaya: 'Batna', commune: 'Batna', adresse: '', filiale: 'Zimou-Express'),
  Agence(nom: 'Agence Tizi Ouzou', wilaya: 'Tizi Ouzou', commune: 'Tizi Ouzou', adresse: '', filiale: 'Yalidine'),
  Agence(nom: 'Agence Béjaïa', wilaya: 'Béjaïa', commune: 'Béjaïa', adresse: '', filiale: 'Yalitec'),
];
