import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/scol_list.dart';
import '../models/list_etudiants.dart';

class dbuse {
  final int version = 1;
  Database? db;

  static final dbuse _dbHelper = dbuse._internal();

  dbuse._internal();

  factory dbuse() => _dbHelper;

  Future<Database> openDb() async {
    if (db == null) {
      db = await openDatabase(
        join(await getDatabasesPath(), 'scol.db'),
        version: version,
        onCreate: (database, version) async {
          await database.execute('''
            CREATE TABLE classes(
              codClass INTEGER PRIMARY KEY,
              nomClass TEXT,
              nbreEtud INTEGER
            )
          ''');

          await database.execute('''
            CREATE TABLE etudiants(
              id INTEGER PRIMARY KEY,
              codClass INTEGER,
              nom TEXT,
              prenom TEXT,
              datNais TEXT,
              FOREIGN KEY(codClass) REFERENCES classes(codClass)
            )
          ''');
        },
      );
    }
    return db!;
  }

  // Récupérer toutes les classes
  Future<List<ScolList>> getClasses() async {
    db ??= await openDb();
    final List<Map<String, dynamic>> maps = await db!.query('classes');
    return List.generate(maps.length, (i) {
      return ScolList(
        maps[i]['codClass'],
        maps[i]['nomClass'],
        maps[i]['nbreEtud'],
      );
    });
  }

  // Insérer une classe
  Future<int> insertClass(ScolList scolList) async {
    db ??= await openDb();
    int codClass = await db!.insert(
      'classes',
      scolList.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return codClass;
  }

  // Insérer un étudiant
  Future<int> insertEtudiants(ListEtudiants etudiant) async {
    db ??= await openDb();
    int id = await db!.insert(
      'etudiants',
      etudiant.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return id;
  }

  // Récupérer tous les étudiants
  Future<List<ListEtudiants>> getEtudiants() async {
    db ??= await openDb();
    final List<Map<String, dynamic>> maps = await db!.query('etudiants');
    return List.generate(maps.length, (i) {
      return ListEtudiants(
        maps[i]['id'],
        maps[i]['codClass'],
        maps[i]['nom'],
        maps[i]['prenom'],
        maps[i]['datNais'],
      );
    });
  }

  // Récupérer les étudiants d'une classe
  Future<List<ListEtudiants>> getEtudiantsByClass(int codClass) async {
    db ??= await openDb();
    final List<Map<String, dynamic>> maps = await db!.query(
      'etudiants',
      where: 'codClass = ?',
      whereArgs: [codClass],
    );
    return List.generate(maps.length, (i) {
      return ListEtudiants(
        maps[i]['id'],
        maps[i]['codClass'],
        maps[i]['nom'],
        maps[i]['prenom'],
        maps[i]['datNais'],
      );
    });
  }

  // Supprimer un étudiant
  Future<int> deleteEtudiant(int id) async {
    db ??= await openDb();
    return await db!.delete(
      'etudiants',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Fermer la base de données
  Future<void> closeDb() async {
    if (db != null) {
      await db!.close();
      db = null;
    }
  }
  // Supprimer une classe et tous ses étudiants
  Future<void> deleteClass(int codClass) async {
    db ??= await openDb();

    // Supprime tous les étudiants de cette classe
    await db!.delete(
      'etudiants',
      where: 'codClass = ?',
      whereArgs: [codClass],
    );

    // Supprime la classe
    await db!.delete(
      'classes',
      where: 'codClass = ?',
      whereArgs: [codClass],
    );
  }

}