import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/pigeon.dart';
import '../models/race.dart';
import '../models/pairing.dart';
import '../models/nest_cycle.dart';

class DatabaseService {
  static Database? _database;
  static const String _databaseName = 'loft_360.db';
  static const int _databaseVersion = 4;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onOpen: _onOpen,
    );
  }

  static Future<void> _onOpen(Database db) async {
    await _ensurePigeonsSchema(db);
  }

  static Future<void> _ensurePigeonsSchema(Database db) async {
    final columns = await db.rawQuery("PRAGMA table_info('pigeons')");
    final names = columns
        .map((c) => (c['name'] as String?)?.toLowerCase())
        .whereType<String>()
        .toSet();

    if (!names.contains('ringyear')) {
      try {
        await db.execute('ALTER TABLE pigeons ADD COLUMN ringYear INTEGER');
      } catch (_) {}

      await db.update(
        'pigeons',
        {'ringYear': DateTime.now().year},
        where: 'ringYear IS NULL',
      );
    }

    if (!names.contains('lifestatus')) {
      try {
        await db.execute("ALTER TABLE pigeons ADD COLUMN lifeStatus TEXT");
      } catch (_) {}

      await db.update(
        'pigeons',
        {'lifeStatus': 'Vivant'},
        where: 'lifeStatus IS NULL',
      );
    }

    if (!names.contains('imagepath')) {
      try {
        await db.execute('ALTER TABLE pigeons ADD COLUMN imagePath TEXT');
      } catch (_) {}
    }
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE pigeons (
        id TEXT PRIMARY KEY,
        ringNumber TEXT UNIQUE NOT NULL,
        ringYear INTEGER NOT NULL,
        name TEXT,
        gender TEXT NOT NULL,
        birthDate TEXT,
        color TEXT NOT NULL,
        breed TEXT NOT NULL,
        motherId TEXT,
        fatherId TEXT,
        childrenIds TEXT,
        isActive INTEGER NOT NULL DEFAULT 1,
        lifeStatus TEXT NOT NULL DEFAULT 'Vivant',
        notes TEXT,
        imagePath TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        FOREIGN KEY (motherId) REFERENCES pigeons(id),
        FOREIGN KEY (fatherId) REFERENCES pigeons(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE races (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        date TEXT NOT NULL,
        departureLocation TEXT NOT NULL,
        distance REAL NOT NULL,
        weatherConditions TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE race_results (
        id TEXT PRIMARY KEY,
        raceId TEXT NOT NULL,
        pigeonId TEXT NOT NULL,
        position INTEGER NOT NULL,
        arrivalTime TEXT NOT NULL,
        flightTime INTEGER NOT NULL,
        speed REAL NOT NULL,
        notes TEXT,
        FOREIGN KEY (raceId) REFERENCES races(id),
        FOREIGN KEY (pigeonId) REFERENCES pigeons(id)
      )
    ''');

    await db.execute('CREATE INDEX idx_pigeon_ring ON pigeons(ringNumber)');
    await db.execute('CREATE INDEX idx_race_date ON races(date)');
    await db.execute('CREATE INDEX idx_race_results_race ON race_results(raceId)');
    await db.execute('CREATE INDEX idx_race_results_pigeon ON race_results(pigeonId)');

    await db.execute('''
      CREATE TABLE pairings (
        id TEXT PRIMARY KEY,
        maleId TEXT NOT NULL,
        femaleId TEXT NOT NULL,
        pairedAt TEXT NOT NULL,
        unpairedAt TEXT,
        notes TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        FOREIGN KEY (maleId) REFERENCES pigeons(id),
        FOREIGN KEY (femaleId) REFERENCES pigeons(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE nest_cycles (
        id TEXT PRIMARY KEY,
        pairingId TEXT NOT NULL,
        laidAt TEXT NOT NULL,
        expectedHatchAt TEXT,
        hatchedAt TEXT,
        ringedAt TEXT,
        eggsCount INTEGER NOT NULL,
        hatchedCount INTEGER NOT NULL,
        notes TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        FOREIGN KEY (pairingId) REFERENCES pairings(id)
      )
    ''');

    await db.execute('CREATE INDEX idx_pairings_active ON pairings(unpairedAt)');
    await db.execute('CREATE INDEX idx_pairings_male ON pairings(maleId)');
    await db.execute('CREATE INDEX idx_pairings_female ON pairings(femaleId)');
    await db.execute('CREATE INDEX idx_nest_cycles_pairing ON nest_cycles(pairingId)');
    await db.execute('CREATE INDEX idx_nest_cycles_laidAt ON nest_cycles(laidAt)');
  }

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE pairings (
          id TEXT PRIMARY KEY,
          maleId TEXT NOT NULL,
          femaleId TEXT NOT NULL,
          pairedAt TEXT NOT NULL,
          unpairedAt TEXT,
          notes TEXT,
          createdAt TEXT NOT NULL,
          updatedAt TEXT NOT NULL,
          FOREIGN KEY (maleId) REFERENCES pigeons(id),
          FOREIGN KEY (femaleId) REFERENCES pigeons(id)
        )
      ''');

      await db.execute('''
        CREATE TABLE nest_cycles (
          id TEXT PRIMARY KEY,
          pairingId TEXT NOT NULL,
          laidAt TEXT NOT NULL,
          expectedHatchAt TEXT,
          hatchedAt TEXT,
          ringedAt TEXT,
          eggsCount INTEGER NOT NULL,
          hatchedCount INTEGER NOT NULL,
          notes TEXT,
          createdAt TEXT NOT NULL,
          updatedAt TEXT NOT NULL,
          FOREIGN KEY (pairingId) REFERENCES pairings(id)
        )
      ''');

      await db.execute('CREATE INDEX idx_pairings_active ON pairings(unpairedAt)');
      await db.execute('CREATE INDEX idx_pairings_male ON pairings(maleId)');
      await db.execute('CREATE INDEX idx_pairings_female ON pairings(femaleId)');
      await db.execute('CREATE INDEX idx_nest_cycles_pairing ON nest_cycles(pairingId)');
      await db.execute('CREATE INDEX idx_nest_cycles_laidAt ON nest_cycles(laidAt)');
    }

    if (oldVersion < 3) {
      try {
        await db.execute('ALTER TABLE pigeons ADD COLUMN ringYear INTEGER');
      } catch (_) {}

      try {
        await db.execute("ALTER TABLE pigeons ADD COLUMN lifeStatus TEXT");
      } catch (_) {}

      await db.update(
        'pigeons',
        {
          'ringYear': DateTime.now().year,
          'lifeStatus': 'Vivant',
        },
        where: 'ringYear IS NULL OR lifeStatus IS NULL',
      );
    }

    if (oldVersion < 4) {
      await db.transaction((txn) async {
        await txn.execute('''
          CREATE TABLE pigeons_new (
            id TEXT PRIMARY KEY,
            ringNumber TEXT UNIQUE NOT NULL,
            ringYear INTEGER NOT NULL,
            name TEXT,
            gender TEXT NOT NULL,
            birthDate TEXT,
            color TEXT NOT NULL,
            breed TEXT NOT NULL,
            motherId TEXT,
            fatherId TEXT,
            childrenIds TEXT,
            isActive INTEGER NOT NULL DEFAULT 1,
            lifeStatus TEXT NOT NULL DEFAULT 'Vivant',
            notes TEXT,
            imagePath TEXT,
            createdAt TEXT NOT NULL,
            updatedAt TEXT NOT NULL,
            FOREIGN KEY (motherId) REFERENCES pigeons_new(id),
            FOREIGN KEY (fatherId) REFERENCES pigeons_new(id)
          )
        ''');

        await txn.execute('''
          INSERT INTO pigeons_new (
            id,
            ringNumber,
            ringYear,
            name,
            gender,
            birthDate,
            color,
            breed,
            motherId,
            fatherId,
            childrenIds,
            isActive,
            lifeStatus,
            notes,
            imagePath,
            createdAt,
            updatedAt
          )
          SELECT
            id,
            ringNumber,
            COALESCE(ringYear, ${DateTime.now().year}),
            name,
            gender,
            birthDate,
            color,
            breed,
            motherId,
            fatherId,
            childrenIds,
            isActive,
            COALESCE(lifeStatus, CASE WHEN isActive = 1 THEN 'Vivant' ELSE 'Perdu' END),
            notes,
            imagePath,
            createdAt,
            updatedAt
          FROM pigeons
        ''');

        await txn.execute('DROP TABLE pigeons');
        await txn.execute('ALTER TABLE pigeons_new RENAME TO pigeons');
        await txn.execute('CREATE INDEX IF NOT EXISTS idx_pigeon_ring ON pigeons(ringNumber)');
      });
    }
  }

  static Future<String> insertPairing(Pairing pairing) async {
    final db = await database;
    await db.insert('pairings', pairing.toMap());
    return pairing.id;
  }

  static Future<List<Pairing>> getAllPairings({bool activeOnly = false}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pairings',
      where: activeOnly ? 'unpairedAt IS NULL' : null,
      orderBy: 'pairedAt DESC',
    );
    return List.generate(maps.length, (i) => Pairing.fromMap(maps[i]));
  }

  static Future<Pairing?> getPairingById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pairings',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Pairing.fromMap(maps.first);
    }
    return null;
  }

  static Future<int> updatePairing(Pairing pairing) async {
    final db = await database;
    return await db.update(
      'pairings',
      pairing.toMap(),
      where: 'id = ?',
      whereArgs: [pairing.id],
    );
  }

  static Future<int> deletePairing(String id) async {
    final db = await database;
    await db.delete('nest_cycles', where: 'pairingId = ?', whereArgs: [id]);
    return await db.delete('pairings', where: 'id = ?', whereArgs: [id]);
  }

  static Future<String> insertNestCycle(NestCycle cycle) async {
    final db = await database;
    await db.insert('nest_cycles', cycle.toMap());
    return cycle.id;
  }

  static Future<List<NestCycle>> getNestCyclesForPairing(String pairingId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'nest_cycles',
      where: 'pairingId = ?',
      whereArgs: [pairingId],
      orderBy: 'laidAt DESC',
    );
    return List.generate(maps.length, (i) => NestCycle.fromMap(maps[i]));
  }

  static Future<int> updateNestCycle(NestCycle cycle) async {
    final db = await database;
    return await db.update(
      'nest_cycles',
      cycle.toMap(),
      where: 'id = ?',
      whereArgs: [cycle.id],
    );
  }

  static Future<int> deleteNestCycle(String id) async {
    final db = await database;
    return await db.delete('nest_cycles', where: 'id = ?', whereArgs: [id]);
  }

  static Future<String> insertPigeon(Pigeon pigeon) async {
    final db = await database;
    try {
      await db.insert('pigeons', pigeon.toMap());
      return pigeon.id;
    } on DatabaseException catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('no column named ringyear') ||
          msg.contains('no column named lifestatus') ||
          msg.contains('no column named imagepath')) {
        await _ensurePigeonsSchema(db);
        await db.insert('pigeons', pigeon.toMap());
        return pigeon.id;
      }
      rethrow;
    }
  }

  static Future<List<Pigeon>> getAllPigeons() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('pigeons');
    return List.generate(maps.length, (i) => Pigeon.fromMap(maps[i]));
  }

  static Future<Pigeon?> getPigeonById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pigeons',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Pigeon.fromMap(maps.first);
    }
    return null;
  }

  static Future<Pigeon?> getPigeonByRingNumber(String ringNumber) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pigeons',
      where: 'ringNumber = ?',
      whereArgs: [ringNumber],
    );
    if (maps.isNotEmpty) {
      return Pigeon.fromMap(maps.first);
    }
    return null;
  }

  static Future<int> updatePigeon(Pigeon pigeon) async {
    final db = await database;
    try {
      return await db.update(
        'pigeons',
        pigeon.toMap(),
        where: 'id = ?',
        whereArgs: [pigeon.id],
      );
    } on DatabaseException catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('no column named ringyear') ||
          msg.contains('no column named lifestatus') ||
          msg.contains('no column named imagepath')) {
        await _ensurePigeonsSchema(db);
        return await db.update(
          'pigeons',
          pigeon.toMap(),
          where: 'id = ?',
          whereArgs: [pigeon.id],
        );
      }
      rethrow;
    }
  }

  static Future<int> deletePigeon(String id) async {
    final db = await database;
    return await db.delete(
      'pigeons',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<String> insertRace(Race race) async {
    final db = await database;
    await db.insert('races', race.toMap());
    return race.id;
  }

  static Future<List<Race>> getAllRaces() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'races',
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) => Race.fromMap(maps[i]));
  }

  static Future<Race?> getRaceById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'races',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Race.fromMap(maps.first);
    }
    return null;
  }

  static Future<int> updateRace(Race race) async {
    final db = await database;
    return await db.update(
      'races',
      race.toMap(),
      where: 'id = ?',
      whereArgs: [race.id],
    );
  }

  static Future<int> deleteRace(String id) async {
    final db = await database;
    return await db.delete(
      'races',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<String> insertRaceResult(RaceResult result) async {
    final db = await database;
    await db.insert('race_results', result.toMap());
    return result.id;
  }

  static Future<List<RaceResult>> getRaceResults(String raceId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'race_results',
      where: 'raceId = ?',
      whereArgs: [raceId],
      orderBy: 'position ASC',
    );
    return List.generate(maps.length, (i) => RaceResult.fromMap(maps[i]));
  }

  static Future<List<RaceResult>> getPigeonRaceResults(String pigeonId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'race_results',
      where: 'pigeonId = ?',
      whereArgs: [pigeonId],
      orderBy: 'arrivalTime DESC',
    );
    return List.generate(maps.length, (i) => RaceResult.fromMap(maps[i]));
  }

  static Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
