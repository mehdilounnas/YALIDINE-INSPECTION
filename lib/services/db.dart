import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';
import '../models/vehicle.dart';
import '../models/inspection.dart';
import '../models/transfer.dart';

class DB {
  static Database? _db;
  static final DB instance = DB._();
  DB._();

  Future<Database> get db async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'yalidine_v2.db');
    return openDatabase(path, version: 1, onCreate: (db, v) async {
      await db.execute('''CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT, prenom TEXT, telephone TEXT, email TEXT,
        role TEXT, wilaya TEXT, agence TEXT, photoPath TEXT,
        password TEXT, createdAt TEXT
      )''');
      await db.execute('''CREATE TABLE vehicles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        immatriculation TEXT, marque TEXT, modele TEXT, type TEXT,
        annee INTEGER, wilaya TEXT, commune TEXT, filiale TEXT,
        agence TEXT, createdAt TEXT
      )''');
      await db.execute('''CREATE TABLE inspections (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vehicleId INTEGER, statut TEXT, inspecteur TEXT,
        lieuInspection TEXT, kilometrage INTEGER,
        observations TEXT, wilaya TEXT, date TEXT,
        gpsPresent INTEGER, gpsFonctionnel INTEGER, gpsRemarque TEXT,
        aspectExterieur TEXT, maintenance TEXT, etatConteneur TEXT,
        freinage TEXT, suspension TEXT, documents TEXT
      )''');
      await db.execute('''CREATE TABLE transfers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vehicleId INTEGER, fromAgence TEXT, fromWilaya TEXT,
        toAgence TEXT, toWilaya TEXT, toFiliale TEXT, motif TEXT, date TEXT
      )''');
      await _seed(db);
    });
  }

  Future<void> _seed(Database db) async {
    final now = DateTime.now().toIso8601String();
    final vehicles = [
      {'immatriculation': '000251-821-16','marque': 'ACI CONTENAIRE','modele': 'ACI CONTENAIRE','type': 'Conteneur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000252-821-16','marque': 'ACI CONTENAIRE','modele': 'ACI CONTENAIRE','type': 'Conteneur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000253-821-16','marque': 'ACI CONTENAIRE','modele': 'ACI CONTENAIRE','type': 'Conteneur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000254-821-16','marque': 'ACI CONTENAIRE','modele': 'ACI CONTENAIRE','type': 'Conteneur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000273-821-16','marque': 'ACI CONTENAIRE','modele': 'ACI CONTENAIRE','type': 'Conteneur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000274-821-16','marque': 'ACI CONTENAIRE','modele': 'ACI CONTENAIRE','type': 'Conteneur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000275-821-16','marque': 'ACI CONTENAIRE','modele': 'ACI CONTENAIRE','type': 'Conteneur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000276-821-16','marque': 'ACI CONTENAIRE','modele': 'ACI CONTENAIRE','type': 'Conteneur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '00111-00-28','marque': 'ACI CONTENAIRE','modele': 'ACI CONTENAIRE','type': 'Conteneur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '00112-00-28','marque': 'ACI CONTENAIRE','modele': 'ACI CONTENAIRE','type': 'Conteneur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '134740-119-16','marque': 'AUDI','modele': 'AUDI','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '002410-921-16','marque': 'BMW','modele': 'BMW','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000018-322-13','marque': 'Chery','modele': 'Chery','type': 'Camionnette','wilaya': 'Tlemcen','commune': 'Tlemcen 13','createdAt': now},
      {'immatriculation': '003183-322-16','marque': 'Chery','modele': 'Chery','type': 'Camionnette','wilaya': 'Sidi Bel Abbès','commune': 'Tlemcen 13','createdAt': now},
      {'immatriculation': '005815-321-16','marque': 'Chery','modele': 'Chery','type': 'Camionnette','wilaya': 'Guelma','commune': 'Constantine 25','createdAt': now},
      {'immatriculation': '005817-321-16','marque': 'Chery','modele': 'Chery','type': 'Camionnette','wilaya': 'M\'Sila','commune': 'Setif 19','createdAt': now},
      {'immatriculation': '005822-321-16','marque': 'Chery','modele': 'Chery','type': 'Fourgon','wilaya': 'Tlemcen','commune': 'Tlemcen 13','createdAt': now},
      {'immatriculation': '006242-321-16','marque': 'Chery','modele': 'Chery','type': 'Camionnette','wilaya': 'Mostaganem','commune': 'Oran 31','createdAt': now},
      {'immatriculation': '008527-122-16','marque': 'Chery','modele': 'Chery','type': 'Fourgon','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '009790-321-16','marque': 'Chery','modele': 'Chery','type': 'Fourgon','wilaya': 'Mascara','commune': 'Tlemcen 13','createdAt': now},
      {'immatriculation': '020261-120-16','marque': 'Chery','modele': 'Chery','type': 'Mini Bus 7 places','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '037255-122-16','marque': 'Chery','modele': 'Chery','type': 'Mini Bus 7 places','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '061815-116-16','marque': 'Chery','modele': 'Chery','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '092345-115-16','marque': 'Chery','modele': 'Chery','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000214-321-13','marque': 'Chery','modele': 'HERBIN','type': 'Camionnette','wilaya': 'Tlemcen','commune': 'Tlemcen 13','createdAt': now},
      {'immatriculation': '005751-319-16','marque': 'Chery','modele': 'HERBIN','type': 'Camionnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '006970-324-16','marque': 'Chery','modele': 'HERBIN','type': 'Fourgon','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '006972-324-16','marque': 'Chery','modele': 'HERBIN','type': 'Fourgon','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '007408-324-16','marque': 'Chery','modele': 'HERBIN','type': 'Camionnette','wilaya': 'Tlemcen','commune': 'Tlemcen 13','createdAt': now},
      {'immatriculation': '010275-319-16','marque': 'Chery','modele': 'HERBIN','type': 'Camionnette','wilaya': 'Ghardaïa','commune': 'Ghardaïa 47','createdAt': now},
      {'immatriculation': '010777-321-16','marque': 'Chery','modele': 'HERBIN','type': 'Camionnette','wilaya': 'Tlemcen','commune': 'Tlemcen 13','createdAt': now},
      {'immatriculation': '091560-119-16','marque': 'Chery','modele': 'HERBIN','type': 'Camionnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '005816-321-16','marque': 'Chery','modele': 'YOKI','type': 'Camionnette','wilaya': 'Relizane','commune': 'Oran 31','createdAt': now},
      {'immatriculation': '006241-321-16','marque': 'Chery','modele': 'YOKI','type': 'Camionnette','wilaya': 'Batna','commune': 'Batna 05','createdAt': now},
      {'immatriculation': '007729-321-16','marque': 'Chery','modele': 'YOKI','type': 'Camionnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '009709-321-16','marque': 'Chery','modele': 'YOKI','type': 'Camionnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '011200-319-16','marque': 'Chery','modele': 'YOKI','type': 'Camionnette','wilaya': 'Skikda','commune': 'Skikda 21','createdAt': now},
      {'immatriculation': '001850-313-16','marque': 'Citroën','modele': 'BERLINGO','type': 'Fourgonnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '00612-313-13','marque': 'Citroën','modele': 'BERLINGO','type': 'Fourgonnette','wilaya': 'Tébessa','commune': 'Batna 05','createdAt': now},
      {'immatriculation': '00653-310-13','marque': 'Citroën','modele': 'BERLINGO','type': 'Fourgonnette','wilaya': 'Tlemcen','commune': 'Tlemcen 13','createdAt': now},
      {'immatriculation': '020378-309-16','marque': 'Citroën','modele': 'BERLINGO','type': 'Fourgonnette','wilaya': 'Tlemcen','commune': 'Tlemcen 13','createdAt': now},
      {'immatriculation': '030242-311-16','marque': 'Citroën','modele': 'BERLINGO','type': 'Fourgonnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '008403-319-16','marque': 'Citroën','modele': 'JUMPER','type': 'Fourgon','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '046901-312-16','marque': 'Citroën','modele': 'JUMPER','type': 'Fourgon','wilaya': 'Batna','commune': 'Batna 05','createdAt': now},
      {'immatriculation': '018721-117-16','marque': 'DACIA','modele': 'DACIA','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '103479-116-16','marque': 'DACIA','modele': 'DACIA','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '149420-115-16','marque': 'DACIA','modele': 'DACIA','type': 'Véhicule léger','wilaya': 'Sétif','commune': 'Setif 19','createdAt': now},
      {'immatriculation': '199352-114-16','marque': 'DACIA','modele': 'DACIA','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '150570-115-16','marque': 'DACIA','modele': 'LOGAN','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '196770-114-16','marque': 'DACIA','modele': 'LOGAN','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '006829-122-16','marque': 'DACIA','modele': 'SANDERO','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '080757-117-16','marque': 'DACIA','modele': 'SANDERO','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000137-225-16','marque': 'DAEWOO','modele': 'DAEWOO','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000138-225-16','marque': 'DAEWOO','modele': 'DAEWOO','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000194-225-16','marque': 'DAEWOO','modele': 'DAEWOO','type': 'Camion','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000309-225-16','marque': 'DAEWOO','modele': 'DAEWOO','type': 'Camion','wilaya': 'Illizi','commune': 'Ghardaïa 47','createdAt': now},
      {'immatriculation': '000369-225-16','marque': 'DAEWOO','modele': 'DAEWOO','type': 'Camion','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000373-225-16','marque': 'DAEWOO','modele': 'DAEWOO','type': 'Camion','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000742-524-16','marque': 'DAEWOO','modele': 'DAEWOO','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '001667-224-16','marque': 'DAEWOO','modele': 'DAEWOO','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '001671-224-16','marque': 'DAEWOO','modele': 'DAEWOO','type': 'Camion tracteur','wilaya': 'Ghardaïa','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '001672-224-16','marque': 'DAEWOO','modele': 'DAEWOO','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '001701-224-16','marque': 'DAEWOO','modele': 'DAEWOO','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '001702-224-16','marque': 'DAEWOO','modele': 'DAEWOO','type': 'Camion','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '001715-224-16','marque': 'DAEWOO','modele': 'DAEWOO','type': 'Camion moyen','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '001716-224-16','marque': 'DAEWOO','modele': 'DAEWOO','type': 'Camion moyen','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '001717-224-16','marque': 'DAEWOO','modele': 'DAEWOO','type': 'Camion moyen','wilaya': 'Ghardaïa','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '001733-224-16','marque': 'DAEWOO','modele': 'DAEWOO','type': 'Camion','wilaya': 'Sétif','commune': 'Setif 19','createdAt': now},
      {'immatriculation': '001734-224-16','marque': 'DAEWOO','modele': 'DAEWOO','type': 'Camion','wilaya': 'Sétif','commune': 'Setif 19','createdAt': now},
      {'immatriculation': '000039-220-16','marque': 'Hyundai','modele': 'HD 120','type': 'Camion moyen','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000348-220-16','marque': 'Hyundai','modele': 'HD 120','type': 'Camion moyen','wilaya': 'Batna','commune': 'Batna 05','createdAt': now},
      {'immatriculation': '000440-220-16','marque': 'Hyundai','modele': 'HD 120','type': 'Camion moyen','wilaya': 'Bordj Bou Arréridj','commune': 'Setif 19','createdAt': now},
      {'immatriculation': '000802-220-16','marque': 'Hyundai','modele': 'HD 120','type': 'Camion moyen','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000860-220-16','marque': 'Hyundai','modele': 'HD 120','type': 'Camion moyen','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '002086-219-16','marque': 'Hyundai','modele': 'HD 120','type': 'Camion moyen','wilaya': 'Tissemsilt','commune': 'Chlef 02','createdAt': now},
      {'immatriculation': '000290-221-16','marque': 'Hyundai','modele': 'HD78','type': 'Camion moyen','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000459-220-16','marque': 'Hyundai','modele': 'HD78','type': 'Camion moyen','wilaya': 'Relizane','commune': 'Oran 31','createdAt': now},
      {'immatriculation': '000661-220-16','marque': 'Hyundai','modele': 'HD78','type': 'Camion moyen','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '001890-219-16','marque': 'Hyundai','modele': 'HD78','type': 'Camion moyen','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '001903-219-16','marque': 'Hyundai','modele': 'HD78','type': 'Camion moyen','wilaya': 'Batna','commune': 'Batna 05','createdAt': now},
      {'immatriculation': '002033-219-16','marque': 'Hyundai','modele': 'HD78','type': 'Camion moyen','wilaya': 'Tlemcen','commune': 'Tlemcen 13','createdAt': now},
      {'immatriculation': '000257-319-16','marque': 'Hyundai','modele': 'HD 35','type': 'Camionnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000275-319-16','marque': 'Hyundai','modele': 'HD 35','type': 'Camionnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000336-320-16','marque': 'Hyundai','modele': 'HD 35','type': 'Camionnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '001067-318-16','marque': 'Hyundai','modele': 'HD 35','type': 'Camionnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '009051-320-16','marque': 'Hyundai','modele': 'HD 35','type': 'Camionnette','wilaya': 'Oran','commune': 'Oran 31','createdAt': now},
      {'immatriculation': '011289-318-16','marque': 'Hyundai','modele': 'HD 35','type': 'Camionnette','wilaya': 'Sétif','commune': 'Setif 19','createdAt': now},
      {'immatriculation': '016264-319-16','marque': 'Hyundai','modele': 'HD 35','type': 'Camionnette','wilaya': 'Batna','commune': 'Batna 05','createdAt': now},
      {'immatriculation': '018275-319-16','marque': 'Hyundai','modele': 'HD 35','type': 'Camionnette','wilaya': 'Blida','commune': 'Blida 09','createdAt': now},
      {'immatriculation': '000285-320-16','marque': 'Hyundai','modele': 'H350','type': 'Fourgon','wilaya': 'Tlemcen','commune': 'Tlemcen 13','createdAt': now},
      {'immatriculation': '001955-320-16','marque': 'Hyundai','modele': 'H350','type': 'Fourgon','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '001973-320-16','marque': 'Hyundai','modele': 'H350','type': 'Fourgon','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '012625-119-16','marque': 'Hyundai','modele': 'ACCENT','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '020821-120-16','marque': 'Hyundai','modele': 'ACCENT','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '027743-119-16','marque': 'Hyundai','modele': 'CRETA','type': 'Véhicule léger','wilaya': 'Constantine','commune': 'Constantine 25','createdAt': now},
      {'immatriculation': '051306-119-16','marque': 'Hyundai','modele': 'CRETA','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000161-422-16','marque': 'Higer','modele': 'Higer','type': 'Bus','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000163-422-16','marque': 'Higer','modele': 'Higer','type': 'Bus','wilaya': 'Oran','commune': 'Oran 31','createdAt': now},
      {'immatriculation': '000241-420-16','marque': 'Higer','modele': 'Higer','type': 'Bus','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000310-213-16','marque': 'Hino','modele': '500','type': 'Camion moyen','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '001139-214-16','marque': 'Hino','modele': '500','type': 'Camion moyen','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '003084-211-16','marque': 'Hino','modele': '500','type': 'Camion moyen','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '003720-212-16','marque': 'Hino','modele': '500','type': 'Camion moyen','wilaya': 'Sétif','commune': 'Setif 19','createdAt': now},
      {'immatriculation': '004420-214-16','marque': 'Hino','modele': '500','type': 'Camion moyen','wilaya': 'Blida','commune': 'Blida 09','createdAt': now},
      {'immatriculation': '000739-524-16','marque': 'Howo','modele': 'Howo','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000740-524-16','marque': 'Howo','modele': 'Howo','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000741-524-16','marque': 'Howo','modele': 'Howo','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000743-524-16','marque': 'Howo','modele': 'Howo','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '002022-415-16','marque': 'ISUZU','modele': 'BUS','type': 'Bus','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000027-220-16','marque': 'ISUZU','modele': 'Isuzu','type': 'Camion moyen','wilaya': 'Illizi','commune': 'Ghardaïa 47','createdAt': now},
      {'immatriculation': '000028-220-16','marque': 'ISUZU','modele': 'Isuzu','type': 'Camion moyen','wilaya': 'Ghardaïa','commune': 'Ghardaïa 47','createdAt': now},
      {'immatriculation': '004606-322-16','marque': 'IVECO','modele': 'DAILY','type': 'Fourgon','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '003039-319-16','marque': 'IVECO','modele': 'IVECO','type': 'Camion moyen','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '004580-319-16','marque': 'IVECO','modele': 'IVECO','type': 'Camion moyen','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000985-320-16','marque': 'KIA','modele': 'K2500','type': 'Camionnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '003717-320-16','marque': 'KIA','modele': 'K2500','type': 'Camionnette','wilaya': 'Tamanrasset','commune': 'Ghardaïa 47','createdAt': now},
      {'immatriculation': '003718-320-16','marque': 'KIA','modele': 'K2500','type': 'Camionnette','wilaya': 'Sétif','commune': 'Setif 19','createdAt': now},
      {'immatriculation': '004503-320-16','marque': 'KIA','modele': 'K2500','type': 'Camionnette','wilaya': 'Constantine','commune': 'Constantine 25','createdAt': now},
      {'immatriculation': '038098-315-16','marque': 'KIA','modele': 'K2700','type': 'Camionnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '038100-315-16','marque': 'KIA','modele': 'K2700','type': 'Camionnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '038311-315-16','marque': 'KIA','modele': 'K2700','type': 'Camionnette','wilaya': 'Relizane','commune': 'Oran 31','createdAt': now},
      {'immatriculation': '002229-321-16','marque': 'KIA','modele': 'KIA','type': 'Camionnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '002327-321-16','marque': 'KIA','modele': 'KIA','type': 'Fourgon','wilaya': 'Blida','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '004746-120-16','marque': 'KIA','modele': 'PICANTO','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '066224-119-16','marque': 'KIA','modele': 'SPORTAGE','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '085851-119-16','marque': 'KIA','modele': 'SPORTAGE','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000266-220-16','marque': 'Mercedes','modele': 'Mercedes','type': 'Camion moyen','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000296-220-16','marque': 'Mercedes','modele': 'Mercedes','type': 'Camion moyen','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '005410-321-16','marque': 'MINI SHACMAN','modele': 'MINI SHACMAN','type': 'Camionnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '007052-321-16','marque': 'MINI SHACMAN','modele': 'MINI SHACMAN','type': 'Camionnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '007481-321-16','marque': 'MINI SHACMAN','modele': 'MINI SHACMAN','type': 'Camionnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000698-416-16','marque': 'Mitsubishi','modele': 'Mitsubishi','type': 'Bus','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '002003-320-16','marque': 'NISSAN','modele': 'NISSAN','type': 'Fourgon','wilaya': 'Oran','commune': 'Oran 31','createdAt': now},
      {'immatriculation': '005002-320-16','marque': 'NISSAN','modele': 'NISSAN','type': 'Fourgon','wilaya': 'Oran','commune': 'Oran 31','createdAt': now},
      {'immatriculation': '005003-320-16','marque': 'NISSAN','modele': 'NISSAN','type': 'Fourgon','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '042954-122-16','marque': 'NISSAN','modele': 'Qashqai','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '150554-115-16','marque': 'PEUGOET','modele': '208','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '040118-122-16','marque': 'PEUGOET','modele': 'EXPERT','type': 'Fourgonnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '025035-313-16','marque': 'PEUGOET','modele': 'PARTNER','type': 'Fourgonnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '031979-311-16','marque': 'PEUGOET','modele': 'PARTNER','type': 'Fourgonnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000058-824-16','marque': 'remorque','modele': 'remorque','type': 'Conteneur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000182-824-16','marque': 'remorque','modele': 'remorque','type': 'Conteneur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '018432-123-16','marque': 'RENAULT','modele': 'CAPTURE','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000538-120-16','marque': 'RENAULT','modele': 'CLIO','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '022758-122-16','marque': 'RENAULT','modele': 'CLIO','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '117955-119-16','marque': 'RENAULT','modele': 'CLIO','type': 'Véhicule léger','wilaya': 'Constantine','commune': 'Constantine 25','createdAt': now},
      {'immatriculation': '011598-318-16','marque': 'RENAULT','modele': 'KANGO','type': 'Fourgonnette','wilaya': 'Annaba','commune': 'Constantine 25','createdAt': now},
      {'immatriculation': '011664-318-16','marque': 'RENAULT','modele': 'KANGO','type': 'Fourgonnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '011961-317-16','marque': 'RENAULT','modele': 'KANGO','type': 'Fourgonnette','wilaya': 'Oran','commune': 'Oran 31','createdAt': now},
      {'immatriculation': '020708-123-16','marque': 'RENAULT','modele': 'KANGO','type': 'Fourgonnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '028481-123-16','marque': 'RENAULT','modele': 'KANGO','type': 'Fourgonnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '002085-322-16','marque': 'RENAULT','modele': 'MASTER','type': 'Fourgon','wilaya': 'Ghardaïa','commune': 'Ghardaïa 47','createdAt': now},
      {'immatriculation': '002304-321-16','marque': 'RENAULT','modele': 'MASTER','type': 'Fourgon','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '003979-322-16','marque': 'RENAULT','modele': 'MASTER','type': 'Fourgon','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '003989-322-16','marque': 'RENAULT','modele': 'MASTER','type': 'Fourgon','wilaya': 'Oran','commune': 'Oran 31','createdAt': now},
      {'immatriculation': '004011-322-16','marque': 'RENAULT','modele': 'MASTER','type': 'Fourgon','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '018232-319-16','marque': 'RENAULT','modele': 'MASTER','type': 'Fourgon','wilaya': 'Annaba','commune': 'Constantine 25','createdAt': now},
      {'immatriculation': '018363-319-16','marque': 'RENAULT','modele': 'MASTER','type': 'Fourgon','wilaya': 'Sétif','commune': 'Setif 19','createdAt': now},
      {'immatriculation': '000029-221-16','marque': 'RENAULT','modele': 'RENAULT','type': 'Camion moyen','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000031-221-16','marque': 'RENAULT','modele': 'RENAULT','type': 'Camion moyen','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '001484-516-16','marque': 'RENAULT','modele': 'RENAULT','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '001486-516-16','marque': 'RENAULT','modele': 'RENAULT','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '011891-119-16','marque': 'RENAULT','modele': 'SYMBOL','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '012147-119-16','marque': 'RENAULT','modele': 'SYMBOL','type': 'Véhicule léger','wilaya': 'Sétif','commune': 'Setif 19','createdAt': now},
      {'immatriculation': '012404-119-16','marque': 'RENAULT','modele': 'SYMBOL','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '060392-115-16','marque': 'RENAULT','modele': 'SYMBOL','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '150552-115-16','marque': 'RENAULT','modele': 'SYMBOL','type': 'Véhicule léger','wilaya': 'Skikda','commune': 'Skikda 21','createdAt': now},
      {'immatriculation': '062535-312-19','marque': 'RENAULT','modele': 'TRAFIC','type': 'Fourgon','wilaya': 'Sétif','commune': 'Setif 19','createdAt': now},
      {'immatriculation': '000030-221-16','marque': 'RENAULT','modele': 'TRUCK','type': 'Camion moyen','wilaya': 'Biskra','commune': 'Batna 05','createdAt': now},
      {'immatriculation': '000032-221-16','marque': 'RENAULT','modele': 'TRUCK','type': 'Camion moyen','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000074-512-16','marque': 'SHACMAN','modele': 'L3000','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000084-521-16','marque': 'SHACMAN','modele': 'L3000','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '005474-321-16','marque': 'SHACMAN','modele': 'L3000','type': 'Camion tracteur','wilaya': 'Constantine','commune': 'Constantine 25','createdAt': now},
      {'immatriculation': '007480-321-16','marque': 'SHACMAN','modele': 'L3000','type': 'Camion tracteur','wilaya': 'Sétif','commune': 'Setif 19','createdAt': now},
      {'immatriculation': '000271-221-16','marque': 'SHACMAN','modele': 'TRUCKS 12T','type': 'Camion tracteur','wilaya': 'El Tarf','commune': 'Skikda 21','createdAt': now},
      {'immatriculation': '001907-219-16','marque': 'SHACMAN','modele': 'TRUCKS 12T','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '001936-219-16','marque': 'SHACMAN','modele': 'TRUCKS 12T','type': 'Camion tracteur','wilaya': 'Ghardaïa','commune': 'Ghardaïa 47','createdAt': now},
      {'immatriculation': '001938-219-16','marque': 'SHACMAN','modele': 'TRUCKS 12T','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '001950-219-16','marque': 'SHACMAN','modele': 'TRUCKS 12T','type': 'Camion tracteur','wilaya': 'Ghardaïa','commune': 'Ghardaïa 47','createdAt': now},
      {'immatriculation': '007076-321-16','marque': 'SHACMAN','modele': 'TRUCKS 12T','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000075-521-16','marque': 'SHACMAN','modele': 'X3000','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000083-521-16','marque': 'SHACMAN','modele': 'X3000','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000106-521-16','marque': 'SHACMAN','modele': 'X3000','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000107-521-16','marque': 'SHACMAN','modele': 'X3000','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '000109-521-16','marque': 'SHACMAN','modele': 'X3000','type': 'Camion tracteur','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '001934-202-16','marque': 'SONACOM','modele': 'K 120','type': 'Camion moyen','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '001120-118-16','marque': 'TOYOTA','modele': 'YARIS','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '003001-923-16','marque': 'VMS','modele': 'TWIS','type': 'Moto','wilaya': 'Sétif','commune': 'Setif 19','createdAt': now},
      {'immatriculation': '003003-923-16','marque': 'VMS','modele': 'TWIS','type': 'Moto','wilaya': 'Sétif','commune': 'Setif 19','createdAt': now},
      {'immatriculation': '003009-923-16','marque': 'VMS','modele': 'TWIS','type': 'Moto','wilaya': 'Sétif','commune': 'Setif 19','createdAt': now},
      {'immatriculation': '002943-923-16','marque': 'VMS','modele': 'VMS','type': 'Moto','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '002944-923-16','marque': 'VMS','modele': 'VMS','type': 'Moto','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '003195-923-16','marque': 'VMS','modele': 'VMS','type': 'Moto','wilaya': 'Oran','commune': 'Oran 31','createdAt': now},
      {'immatriculation': '003196-923-16','marque': 'VMS','modele': 'VMS','type': 'Moto','wilaya': 'Oran','commune': 'Oran 31','createdAt': now},
      {'immatriculation': '003203-923-16','marque': 'VMS','modele': 'VMS','type': 'Moto','wilaya': 'Batna','commune': 'Batna 05','createdAt': now},
      {'immatriculation': '003205-923-16','marque': 'VMS','modele': 'VMS','type': 'Moto','wilaya': 'Sétif','commune': 'Setif 19','createdAt': now},
      {'immatriculation': '009286-319-21','marque': 'Volkswagen','modele': 'CADDY','type': 'Véhicule léger','wilaya': 'Skikda','commune': 'Skikda 21','createdAt': now},
      {'immatriculation': '010725-120-16','marque': 'Volkswagen','modele': 'CADDY','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '018128-319-19','marque': 'Volkswagen','modele': 'CADDY','type': 'Camionnette','wilaya': 'Sétif','commune': 'Setif 19','createdAt': now},
      {'immatriculation': '121620-119-16','marque': 'Volkswagen','modele': 'CADDY','type': 'Véhicule léger','wilaya': 'Batna','commune': 'Batna 05','createdAt': now},
      {'immatriculation': '006558-118-16','marque': 'Volkswagen','modele': 'GOLF','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '104496-117-16','marque': 'Volkswagen','modele': 'GOLF','type': 'Véhicule léger','wilaya': 'Batna','commune': 'Batna 05','createdAt': now},
      {'immatriculation': '017471-120-16','marque': 'Volkswagen','modele': 'TIGUAN','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '035255-122-16','marque': 'Volkswagen','modele': 'TIGUAN','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '019409-319-16','marque': 'Volkswagen','modele': 'Volkswagen','type': 'Camionnette','wilaya': 'Constantine','commune': 'Constantine 25','createdAt': now},
      {'immatriculation': '005904-00-16','marque': 'FIAT','modele': '500','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '027216-123-16','marque': 'FIAT','modele': '500','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '003494-323-16','marque': 'FIAT','modele': 'DOBLO','type': 'Fourgonnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '012184-323-16','marque': 'FIAT','modele': 'DOBLO','type': 'Fourgonnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '012321-324-16','marque': 'FIAT','modele': 'DOBLO','type': 'Fourgonnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '012477-324-16','marque': 'FIAT','modele': 'DOBLO','type': 'Fourgonnette','wilaya': 'Oran','commune': 'Oran 31','createdAt': now},
      {'immatriculation': '013014-324-16','marque': 'FIAT','modele': 'DOBLO','type': 'Fourgonnette','wilaya': 'Batna','commune': 'Batna 05','createdAt': now},
      {'immatriculation': '013046-323-16','marque': 'FIAT','modele': 'DOBLO','type': 'Fourgonnette','wilaya': 'Tlemcen','commune': 'Tlemcen 13','createdAt': now},
      {'immatriculation': '013117-324-16','marque': 'FIAT','modele': 'DOBLO','type': 'Fourgonnette','wilaya': 'Annaba','commune': 'Constantine 25','createdAt': now},
      {'immatriculation': '013147-324-16','marque': 'FIAT','modele': 'DOBLO','type': 'Fourgonnette','wilaya': 'Skikda','commune': 'Skikda 21','createdAt': now},
      {'immatriculation': '013376-323-16','marque': 'FIAT','modele': 'DOBLO','type': 'Fourgonnette','wilaya': 'Touggourt','commune': 'Ghardaïa 47','createdAt': now},
      {'immatriculation': '014096-324-16','marque': 'FIAT','modele': 'DOBLO','type': 'Fourgonnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '014642-324-16','marque': 'FIAT','modele': 'DOBLO','type': 'Fourgonnette','wilaya': 'Ouargla','commune': 'Ghardaïa 47','createdAt': now},
      {'immatriculation': '015735-324-16','marque': 'FIAT','modele': 'DOBLO','type': 'Fourgonnette','wilaya': 'Ouargla','commune': 'Ghardaïa 47','createdAt': now},
      {'immatriculation': '015745-324-16','marque': 'FIAT','modele': 'DOBLO','type': 'Fourgonnette','wilaya': 'Constantine','commune': 'Constantine 25','createdAt': now},
      {'immatriculation': '016700-324-16','marque': 'FIAT','modele': 'DOBLO','type': 'Fourgonnette','wilaya': 'Oum El Bouaghi','commune': 'Constantine 25','createdAt': now},
      {'immatriculation': '018327-324-16','marque': 'FIAT','modele': 'DOBLO','type': 'Fourgonnette','wilaya': 'Sétif','commune': 'Setif 19','createdAt': now},
      {'immatriculation': '020578-324-16','marque': 'FIAT','modele': 'DOBLO','type': 'Fourgonnette','wilaya': 'Tlemcen','commune': 'Tlemcen 13','createdAt': now},
      {'immatriculation': '005108-323-16','marque': 'FIAT','modele': 'DUCATO','type': 'Fourgon','wilaya': 'Oran','commune': 'Oran 31','createdAt': now},
      {'immatriculation': '013223-323-16','marque': 'FIAT','modele': 'DUCATO','type': 'Fourgon','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '013378-323-16','marque': 'FIAT','modele': 'DUCATO','type': 'Fourgon','wilaya': 'Annaba','commune': 'Constantine 25','createdAt': now},
      {'immatriculation': '014702-323-16','marque': 'FIAT','modele': 'DUCATO','type': 'Fourgon','wilaya': 'Blida','commune': 'Blida 09','createdAt': now},
      {'immatriculation': '004943-323-16','marque': 'FIAT','modele': 'SCUDO','type': 'Fourgonnette','wilaya': 'Jijel','commune': 'Mila 43','createdAt': now},
      {'immatriculation': '004987-323-16','marque': 'FIAT','modele': 'SCUDO','type': 'Fourgonnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '004991-323-16','marque': 'FIAT','modele': 'SCUDO','type': 'Fourgonnette','wilaya': 'Chlef','commune': 'Chlef 02','createdAt': now},
      {'immatriculation': '005007-323-16','marque': 'FIAT','modele': 'SCUDO','type': 'Fourgonnette','wilaya': 'Mostaganem','commune': 'Oran 31','createdAt': now},
      {'immatriculation': '005081-323-16','marque': 'FIAT','modele': 'SCUDO','type': 'Fourgonnette','wilaya': 'Bordj Bou Arréridj','commune': 'Setif 19','createdAt': now},
      {'immatriculation': '005082-323-16','marque': 'FIAT','modele': 'SCUDO','type': 'Fourgonnette','wilaya': 'Constantine','commune': 'Constantine 25','createdAt': now},
      {'immatriculation': '005084-323-16','marque': 'FIAT','modele': 'SCUDO','type': 'Fourgonnette','wilaya': 'Mila','commune': 'Mila 43','createdAt': now},
      {'immatriculation': '005097-323-16','marque': 'FIAT','modele': 'SCUDO','type': 'Fourgonnette','wilaya': 'Batna','commune': 'Batna 05','createdAt': now},
      {'immatriculation': '005107-323-16','marque': 'FIAT','modele': 'SCUDO','type': 'Fourgonnette','wilaya': 'Sidi Bel Abbès','commune': 'Tlemcen 13','createdAt': now},
      {'immatriculation': '032690-124-16','marque': 'FIAT','modele': 'TIPO','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '032692-124-16','marque': 'FIAT','modele': 'TIPO','type': 'Véhicule léger','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
      {'immatriculation': '048837-00-16','marque': 'FIAT','modele': 'TIPO','type': 'Véhicule léger','wilaya': 'Mila','commune': 'Mila 43','createdAt': now},
      {'immatriculation': '06640-312-16','marque': 'FORD','modele': 'FORD','type': 'Camionnette','wilaya': 'Alger','commune': 'El Djoumhouria','createdAt': now},
    ];
    for (final v in vehicles) await db.insert('vehicles', v);
  }

  // ── USERS ─────────────────────────────────────────────────
  Future<int> registerUser(AppUser u) async {
    final d = await db;
    final map = u.toMap()..remove('id');
    return d.insert('users', map);
  }

  Future<AppUser?> loginUser(String email, String password) async {
    final d = await db;
    final rows = await d.query('users', where: 'email = ? AND password = ?', whereArgs: [email.trim().toLowerCase(), password]);
    if (rows.isEmpty) return null;
    return AppUser.fromMap(rows.first);
  }

  Future<bool> emailExists(String email) async {
    final d = await db;
    final rows = await d.query('users', where: 'email = ?', whereArgs: [email.trim().toLowerCase()]);
    return rows.isNotEmpty;
  }

  Future<void> updateUser(AppUser u) async {
    final d = await db;
    await d.update('users', u.toMap(), where: 'id = ?', whereArgs: [u.id]);
  }

  Future<AppUser?> getUser(int id) async {
    final d = await db;
    final rows = await d.query('users', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return AppUser.fromMap(rows.first);
  }

  // ── VEHICLES ──────────────────────────────────────────────
  Future<List<Vehicle>> getVehicles({String? wilaya, String? type, String? search}) async {
    final d = await db;
    String where = '1=1';
    List<dynamic> args = [];
    if (wilaya != null && wilaya.isNotEmpty) { where += ' AND wilaya = ?'; args.add(wilaya); }
    if (type != null && type.isNotEmpty) { where += ' AND type = ?'; args.add(type); }
    if (search != null && search.isNotEmpty) {
      where += ' AND (immatriculation LIKE ? OR marque LIKE ? OR modele LIKE ?)';
      args.addAll(['%$search%', '%$search%', '%$search%']);
    }
    final rows = await d.query('vehicles', where: where, whereArgs: args, orderBy: 'marque ASC, modele ASC');
    return rows.map(Vehicle.fromMap).toList();
  }

  Future<Vehicle?> getVehicle(int id) async {
    final d = await db;
    final rows = await d.query('vehicles', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Vehicle.fromMap(rows.first);
  }

  Future<int> insertVehicle(Vehicle v) async {
    final d = await db;
    return d.insert('vehicles', v.toMap()..remove('id'));
  }

  Future<void> updateVehicle(Vehicle v) async {
    final d = await db;
    await d.update('vehicles', v.toMap(), where: 'id = ?', whereArgs: [v.id]);
  }

  Future<void> deleteVehicle(int id) async {
    final d = await db;
    await d.delete('vehicles', where: 'id = ?', whereArgs: [id]);
    await d.delete('inspections', where: 'vehicleId = ?', whereArgs: [id]);
    await d.delete('transfers', where: 'vehicleId = ?', whereArgs: [id]);
  }

  Future<int> countVehicles() async {
    final d = await db;
    final r = await d.rawQuery('SELECT COUNT(*) as c FROM vehicles');
    return Sqflite.firstIntValue(r) ?? 0;
  }

  Future<Map<String, int>> getVehicleCountByWilaya() async {
    final d = await db;
    final rows = await d.rawQuery('SELECT wilaya, COUNT(*) as c FROM vehicles WHERE wilaya IS NOT NULL GROUP BY wilaya ORDER BY c DESC');
    return {for (final r in rows) r['wilaya'] as String: r['c'] as int};
  }

  Future<Map<String, int>> getVehicleCountByType() async {
    final d = await db;
    final rows = await d.rawQuery('SELECT type, COUNT(*) as c FROM vehicles GROUP BY type ORDER BY c DESC');
    return {for (final r in rows) r['type'] as String: r['c'] as int};
  }

  Future<List<String>> getWilayas() async {
    final d = await db;
    final rows = await d.rawQuery('SELECT DISTINCT wilaya FROM vehicles WHERE wilaya IS NOT NULL ORDER BY wilaya');
    return rows.map((r) => r['wilaya'] as String).toList();
  }

  // ── INSPECTIONS ───────────────────────────────────────────
  Future<List<Inspection>> getInspections({int? vehicleId, DateTime? from, DateTime? to, String? wilaya}) async {
    final d = await db;
    String where = '1=1';
    List<dynamic> args = [];
    if (vehicleId != null) { where += ' AND vehicleId = ?'; args.add(vehicleId); }
    if (from != null) { where += ' AND date >= ?'; args.add(from.toIso8601String()); }
    if (to != null) { where += ' AND date <= ?'; args.add(to.add(Duration(days: 1)).toIso8601String()); }
    if (wilaya != null && wilaya.isNotEmpty) { where += ' AND wilaya = ?'; args.add(wilaya); }
    final rows = await d.query('inspections', where: where, whereArgs: args, orderBy: 'date DESC');
    return rows.map(Inspection.fromMap).toList();
  }

  Future<Inspection?> getLatestInspection(int vehicleId) async {
    final d = await db;
    final rows = await d.query('inspections', where: 'vehicleId = ?', whereArgs: [vehicleId], orderBy: 'date DESC', limit: 1);
    if (rows.isEmpty) return null;
    return Inspection.fromMap(rows.first);
  }

  Future<int> insertInspection(Inspection i) async {
    final d = await db;
    return d.insert('inspections', i.toMap()..remove('id'));
  }

  Future<Map<String, int>> getInspectionStats({DateTime? from, DateTime? to, String? wilaya}) async {
    final list = await getInspections(from: from, to: to, wilaya: wilaya);
    return {
      'total': list.length,
      'conforme': list.where((i) => i.statut == 'Conforme').length,
      'sousReserve': list.where((i) => i.statut == 'Sous réserve').length,
      'nonConforme': list.where((i) => i.statut == 'Non conforme').length,
    };
  }

  // ── TRANSFERS ─────────────────────────────────────────────
  Future<List<Transfer>> getTransfers({int? vehicleId}) async {
    final d = await db;
    final rows = vehicleId != null
        ? await d.query('transfers', where: 'vehicleId = ?', whereArgs: [vehicleId], orderBy: 'date DESC')
        : await d.query('transfers', orderBy: 'date DESC');
    return rows.map(Transfer.fromMap).toList();
  }

  Future<int> insertTransfer(Transfer t) async {
    final d = await db;
    return d.insert('transfers', t.toMap()..remove('id'));
  }
}
