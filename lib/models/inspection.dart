import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class InspectionItem {
  final String nom;
  String valeur;
  String remarque;
  InspectionItem({required this.nom, this.valeur = 'BON', this.remarque = ''});
  Map<String, dynamic> toMap() => {'nom': nom, 'valeur': valeur, 'remarque': remarque};
  factory InspectionItem.fromMap(Map<String, dynamic> m) =>
      InspectionItem(nom: m['nom'] ?? '', valeur: m['valeur'] ?? 'BON', remarque: m['remarque'] ?? '');
}

class MaintenanceItem {
  final String nom;
  bool effectuee;
  String km;
  String remarque;
  MaintenanceItem({required this.nom, this.effectuee = false, this.km = '', this.remarque = ''});
  Map<String, dynamic> toMap() => {'nom': nom, 'effectuee': effectuee, 'km': km, 'remarque': remarque};
  factory MaintenanceItem.fromMap(Map<String, dynamic> m) =>
      MaintenanceItem(nom: m['nom'] ?? '', effectuee: m['effectuee'] == true, km: m['km'] ?? '', remarque: m['remarque'] ?? '');
}

class DocumentItem {
  final String nom;
  String valeur;
  String date;
  String remarque;
  DocumentItem({required this.nom, this.valeur = 'VALIDE', this.date = '', this.remarque = ''});
  Map<String, dynamic> toMap() => {'nom': nom, 'valeur': valeur, 'date': date, 'remarque': remarque};
  factory DocumentItem.fromMap(Map<String, dynamic> m) =>
      DocumentItem(nom: m['nom'] ?? '', valeur: m['valeur'] ?? 'VALIDE', date: m['date'] ?? '', remarque: m['remarque'] ?? '');
}

class Inspection {
  final int? id;
  final int vehicleId;
  String statut;
  final String? inspecteur;
  final String? lieuInspection;
  final int? kilometrage;
  final String? observations;
  final String? wilaya;
  final DateTime date;
  List<InspectionItem> aspectExterieur;
  bool gpsPresent;
  bool gpsFonctionnel;
  String gpsRemarque;
  List<MaintenanceItem> maintenance;
  List<InspectionItem> etatConteneur;
  List<InspectionItem> freinage;
  List<InspectionItem> suspension;
  List<DocumentItem> documents;

  Inspection({
    this.id, required this.vehicleId, required this.statut,
    this.inspecteur, this.lieuInspection, this.kilometrage,
    this.observations, this.wilaya, DateTime? date,
    List<InspectionItem>? aspectExterieur,
    this.gpsPresent = true, this.gpsFonctionnel = true, this.gpsRemarque = '',
    List<MaintenanceItem>? maintenance,
    List<InspectionItem>? etatConteneur,
    List<InspectionItem>? freinage,
    List<InspectionItem>? suspension,
    List<DocumentItem>? documents,
  }) : date = date ?? DateTime.now(),
       aspectExterieur = aspectExterieur ?? defaultAspect(),
       maintenance = maintenance ?? defaultMaintenance(),
       etatConteneur = etatConteneur ?? defaultConteneur(),
       freinage = freinage ?? defaultFreinage(),
       suspension = suspension ?? defaultSuspension(),
       documents = documents ?? defaultDocuments();

  Color get statutColor {
    switch (statut) {
      case 'Conforme': return const Color(0xFF34C759);
      case 'Sous réserve': return const Color(0xFFFF9500);
      default: return const Color(0xFFFF3B30);
    }
  }

  void computeStatut() {
    final allItems = [...aspectExterieur, ...etatConteneur, ...freinage, ...suspension];
    final hasMauvais = allItems.any((i) => i.valeur == 'MAUVAIS');
    final hasMoyen = allItems.any((i) => i.valeur == 'MOYEN');
    final hasInvalid = documents.any((d) => d.valeur == 'INVALIDE');
    if (hasMauvais || hasInvalid) { statut = 'Non conforme'; }
    else if (hasMoyen) { statut = 'Sous réserve'; }
    else { statut = 'Conforme'; }
  }

  static List<InspectionItem> defaultAspect() => [
    InspectionItem(nom: 'Propreté'), InspectionItem(nom: 'Carrosserie'),
    InspectionItem(nom: 'Phares'), InspectionItem(nom: 'Pare-brise'),
    InspectionItem(nom: 'Rétroviseur extérieur'), InspectionItem(nom: 'Éclairage / Signalisation'),
    InspectionItem(nom: 'Pneus / Roues'),
  ];

  static List<MaintenanceItem> defaultMaintenance() => [
    MaintenanceItem(nom: 'Vidange moteur'), MaintenanceItem(nom: 'Vidange boîte à vitesse'),
    MaintenanceItem(nom: 'Vidange pont'), MaintenanceItem(nom: 'Vidange liquide refroidissement'),
    MaintenanceItem(nom: 'Changement filtre air'), MaintenanceItem(nom: 'Changement filtre huile'),
    MaintenanceItem(nom: 'Changement filtre carburant'),
  ];

  static List<InspectionItem> defaultConteneur() => [
    InspectionItem(nom: 'Carrosserie conteneur'), InspectionItem(nom: 'Portes'),
    InspectionItem(nom: 'Joints porte arrière'), InspectionItem(nom: 'Joints porte latérale'),
    InspectionItem(nom: 'Étanchéité'),
  ];

  static List<InspectionItem> defaultFreinage() => [
    InspectionItem(nom: 'Plaquettes de frein'), InspectionItem(nom: 'Tambours'),
    InspectionItem(nom: 'Liquide de frein'), InspectionItem(nom: 'Frein à main'),
  ];

  static List<InspectionItem> defaultSuspension() => [
    InspectionItem(nom: 'Amortisseurs'), InspectionItem(nom: 'Biellettes de suspension'),
    InspectionItem(nom: 'Rotules de direction'), InspectionItem(nom: 'Ressorts'),
  ];

  static List<DocumentItem> defaultDocuments() => [
    DocumentItem(nom: 'Assurance'), DocumentItem(nom: 'Assurance marchandise'),
    DocumentItem(nom: 'Permis de circulation'), DocumentItem(nom: 'Carnet d\'entretien'),
    DocumentItem(nom: 'Contrôle technique'), DocumentItem(nom: 'Visite'),
  ];

  Map<String, dynamic> toMap() => {
    'id': id, 'vehicleId': vehicleId, 'statut': statut,
    'inspecteur': inspecteur, 'lieuInspection': lieuInspection,
    'kilometrage': kilometrage, 'observations': observations,
    'wilaya': wilaya, 'date': date.toIso8601String(),
    'gpsPresent': gpsPresent ? 1 : 0, 'gpsFonctionnel': gpsFonctionnel ? 1 : 0,
    'gpsRemarque': gpsRemarque,
    'aspectExterieur': jsonEncode(aspectExterieur.map((e) => e.toMap()).toList()),
    'maintenance': jsonEncode(maintenance.map((e) => e.toMap()).toList()),
    'etatConteneur': jsonEncode(etatConteneur.map((e) => e.toMap()).toList()),
    'freinage': jsonEncode(freinage.map((e) => e.toMap()).toList()),
    'suspension': jsonEncode(suspension.map((e) => e.toMap()).toList()),
    'documents': jsonEncode(documents.map((e) => e.toMap()).toList()),
  };

  factory Inspection.fromMap(Map<String, dynamic> m) {
    List<InspectionItem> pi(String? j) {
      if (j == null || j.isEmpty) return [];
      try { return (jsonDecode(j) as List).map((e) => InspectionItem.fromMap(e)).toList(); } catch (_) { return []; }
    }
    List<MaintenanceItem> pm(String? j) {
      if (j == null || j.isEmpty) return [];
      try { return (jsonDecode(j) as List).map((e) => MaintenanceItem.fromMap(e)).toList(); } catch (_) { return []; }
    }
    List<DocumentItem> pd(String? j) {
      if (j == null || j.isEmpty) return [];
      try { return (jsonDecode(j) as List).map((e) => DocumentItem.fromMap(e)).toList(); } catch (_) { return []; }
    }
    return Inspection(
      id: m['id'], vehicleId: m['vehicleId'], statut: m['statut'] ?? 'Non conforme',
      inspecteur: m['inspecteur'], lieuInspection: m['lieuInspection'],
      kilometrage: m['kilometrage'], observations: m['observations'],
      wilaya: m['wilaya'],
      date: m['date'] != null ? DateTime.parse(m['date']) : DateTime.now(),
      gpsPresent: (m['gpsPresent'] ?? 1) == 1, gpsFonctionnel: (m['gpsFonctionnel'] ?? 1) == 1,
      gpsRemarque: m['gpsRemarque'] ?? '',
      aspectExterieur: pi(m['aspectExterieur']).isNotEmpty ? pi(m['aspectExterieur']) : Inspection.defaultAspect(),
      maintenance: pm(m['maintenance']).isNotEmpty ? pm(m['maintenance']) : Inspection.defaultMaintenance(),
      etatConteneur: pi(m['etatConteneur']).isNotEmpty ? pi(m['etatConteneur']) : Inspection.defaultConteneur(),
      freinage: pi(m['freinage']).isNotEmpty ? pi(m['freinage']) : Inspection.defaultFreinage(),
      suspension: pi(m['suspension']).isNotEmpty ? pi(m['suspension']) : Inspection.defaultSuspension(),
      documents: pd(m['documents']).isNotEmpty ? pd(m['documents']) : Inspection.defaultDocuments(),
    );
  }
}

const List<String> statutOptions = ['Conforme', 'Sous réserve', 'Non conforme'];
