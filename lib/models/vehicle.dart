class Vehicle {
  final int? id;
  final String immatriculation;
  final String marque;
  final String modele;
  final String type;
  final int? annee;
  final String? wilaya;
  final String? commune;
  final String? filiale;
  final String? agence;
  final DateTime createdAt;

  Vehicle({
    this.id, required this.immatriculation, required this.marque,
    required this.modele, required this.type, this.annee,
    this.wilaya, this.commune, this.filiale, this.agence, DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    'id': id, 'immatriculation': immatriculation, 'marque': marque,
    'modele': modele, 'type': type, 'annee': annee,
    'wilaya': wilaya, 'commune': commune, 'filiale': filiale,
    'agence': agence, 'createdAt': createdAt.toIso8601String(),
  };

  factory Vehicle.fromMap(Map<String, dynamic> m) => Vehicle(
    id: m['id'], immatriculation: m['immatriculation'] ?? '',
    marque: m['marque'] ?? '', modele: m['modele'] ?? '',
    type: m['type'] ?? '', annee: m['annee'],
    wilaya: m['wilaya'], commune: m['commune'],
    filiale: m['filiale'], agence: m['agence'],
    createdAt: m['createdAt'] != null ? DateTime.parse(m['createdAt']) : DateTime.now(),
  );

  Vehicle copyWith({String? wilaya, String? commune, String? filiale, String? agence,
      String? immatriculation, String? marque, String? modele, String? type, int? annee}) => Vehicle(
    id: id, immatriculation: immatriculation ?? this.immatriculation,
    marque: marque ?? this.marque, modele: modele ?? this.modele,
    type: type ?? this.type, annee: annee ?? this.annee,
    wilaya: wilaya ?? this.wilaya, commune: commune ?? this.commune,
    filiale: filiale ?? this.filiale, agence: agence ?? this.agence,
    createdAt: createdAt,
  );
}

const List<String> vehicleTypes = [
  'Bus', 'Camion', 'Camion moyen', 'Camion tracteur',
  'Camionnette', 'Conteneur', 'Fourgon', 'Fourgonnette',
  'Mini Bus 7 places', 'Moto', 'Véhicule léger',
];

const List<String> wilayas = [
  'Adrar', 'Chlef', 'Laghouat', 'Oum El Bouaghi', 'Batna',
  'Béjaïa', 'Biskra', 'Béchar', 'Blida', 'Bouira',
  'Tamanrasset', 'Tébessa', 'Tlemcen', 'Tiaret', 'Tizi Ouzou',
  'Alger', 'Djelfa', 'Jijel', 'Sétif', 'Saïda',
  'Skikda', 'Sidi Bel Abbès', 'Annaba', 'Guelma', 'Constantine',
  'Médéa', 'Mostaganem', 'M\'Sila', 'Mascara', 'Ouargla',
  'Oran', 'El Bayadh', 'Illizi', 'Bordj Bou Arréridj', 'Boumerdès',
  'El Tarf', 'Tindouf', 'Tissemsilt', 'El Oued', 'Khenchela',
  'Souk Ahras', 'Tipaza', 'Mila', 'Aïn Defla', 'Naâma',
  'Aïn Témouchent', 'Ghardaïa', 'Relizane', 'Timimoun',
  'Bordj Badji Mokhtar', 'Ouled Djellal', 'Béni Abbès', 'In Salah',
  'In Guezzam', 'Touggourt', 'Djanet', 'El M\'Ghair', 'El Meniaa',
  'Aflou', 'Barika', 'Ksar Chellala', 'Messaad', 'Aïn Oussera',
  'Bou Saâda', 'El Abiodh Sidi Cheikh', 'El Kantara',
  'Bir El Ater', 'Ksar El Boukhari', 'El Aricha',
];

const List<String> filiales = [
  'Easy & Speed', 'Guepex', 'SpeedMail',
  'WeCan Services', 'YALIDINE', 'Yalidine',
  'Yalitec', 'Zimou-Express',
];
