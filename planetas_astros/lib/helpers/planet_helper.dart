import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

const String idColumn = "idColumn";
const String nomeColumn = "nomeColumn";
const String diametroColumn = "diametroColumn";
const String tipoColumn = "tipoColumn";
const String corPredominanteColumn = "corPredominanteColumn";
const String massaColumn = "massaColumn";

const String planetTable = "planetTable";

class Planet {
  int? id;
  String nome;
  double? diametro;
  double? massa;
  String tipo;
  String corPredominante;

  Planet({
    this.id,
    required this.nome,
    this.diametro,
    this.massa,
    required this.tipo,
    this.corPredominante = '#FFFFFF',
  });

  Planet.fromMap(Map<String, dynamic> map)
      : id = map[idColumn],
        nome = map[nomeColumn],
        diametro = map[diametroColumn],
        massa = map[massaColumn],
        tipo = map[tipoColumn],
        corPredominante = map[corPredominanteColumn] ?? '#FFFFFF';

  Map<String, dynamic> toMap() {
    Map<String, dynamic> map = {
      nomeColumn: nome,
      diametroColumn: diametro,
      massaColumn: massa,
      tipoColumn: tipo,
      corPredominanteColumn: corPredominante,
    };
    if (id != null) {
      map[idColumn] = id;
    }
    return map;
  }

  @override
  String toString() {
    return "Planet(id: $id, nome: $nome, diametro: $diametro, massa: $massa, tipo: $tipo, cor: $corPredominante)";
  }
}

class PlanetHelper {
  static final PlanetHelper _instance = PlanetHelper._internal();
  factory PlanetHelper() => _instance;
  PlanetHelper._internal();

  Database? _db;

  Future<Database> get db async {
    if (_db != null) {
      return _db!;
    }
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, "planetas_retro_v1.db");

    return await openDatabase(path, version: 1,
        onCreate: (Database db, int newerVersion) async {
      await db.execute(
          "CREATE TABLE $planetTable($idColumn INTEGER PRIMARY KEY, $nomeColumn TEXT, $diametroColumn REAL, $massaColumn REAL, $tipoColumn TEXT, $corPredominanteColumn TEXT)");
    });
  }

  Future<Planet> savePlanet(Planet planet) async {
    Database db = await this.db;
    planet.id = await db.insert(planetTable, planet.toMap());
    return planet;
  }

  Future<List<Planet>> getAllPlanets() async {
    Database db = await this.db;
    List<Map<String, dynamic>> listMap = await db.query(planetTable);
    return listMap.map((map) => Planet.fromMap(map)).toList();
  }

  Future<int> deletePlanet(int id) async {
    Database db = await this.db;
    return await db
        .delete(planetTable, where: "$idColumn = ?", whereArgs: [id]);
  }

  Future<int> updatePlanet(Planet planet) async {
    Database db = await this.db;
    return await db.update(planetTable, planet.toMap(),
        where: "$idColumn = ?", whereArgs: [planet.id]);
  }
}
