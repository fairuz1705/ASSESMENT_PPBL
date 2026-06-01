import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:tubesppbl/models/booking_model.dart';
import 'package:tubesppbl/models/partner_model.dart';
import 'package:tubesppbl/models/training_model.dart';

class DatabaseHelper {
  static Database? _database;
  static const String databaseName = 'sportlink.db';

  // Singleton instance
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();
  DatabaseHelper._privateConstructor();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final pathString = join(dbPath, databaseName);

    return await openDatabase(
      pathString,
      version: 4,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      try {
        await db.execute('ALTER TABLE partner_requests ADD COLUMN distance_km REAL DEFAULT 0.0');
      } catch (e) {
        // Ignore if column already exists
      }

      await db.execute('''
        CREATE TABLE IF NOT EXISTS room_participants (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          room_id INTEGER NOT NULL,
          participant_name TEXT NOT NULL
        )
      ''');
    }
    
    if (oldVersion < 4) {
      // Drop version 3 training tables if they exist
      await db.execute('DROP TABLE IF EXISTS training_sessions');
      await db.execute('DROP TABLE IF EXISTS training_participants');
      
      // Create Personal Trainings table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS personal_trainings (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          sport_type TEXT NOT NULL,
          date TEXT NOT NULL,
          time TEXT NOT NULL,
          description TEXT NOT NULL,
          is_completed INTEGER NOT NULL DEFAULT 0,
          notes TEXT
        )
      ''');
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create Bookings Table
    await db.execute('''
      CREATE TABLE bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        field_name TEXT NOT NULL,
        booking_date TEXT NOT NULL,
        booking_time TEXT NOT NULL,
        sport_type TEXT NOT NULL
      )
    ''');

    // Create Partner Requests Table
    await db.execute('''
      CREATE TABLE partner_requests (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        creator_name TEXT NOT NULL,
        sport_type TEXT NOT NULL,
        match_date TEXT NOT NULL,
        match_time TEXT NOT NULL,
        venue TEXT NOT NULL,
        slots_needed INTEGER NOT NULL,
        distance_km REAL NOT NULL DEFAULT 0.0
      )
    ''');

    // Create Room Participants Table
    await db.execute('''
      CREATE TABLE room_participants (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        room_id INTEGER NOT NULL,
        participant_name TEXT NOT NULL,
        FOREIGN KEY (room_id) REFERENCES partner_requests (id) ON DELETE CASCADE
      )
    ''');

    // Create Personal Trainings Table
    await db.execute('''
      CREATE TABLE personal_trainings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        sport_type TEXT NOT NULL,
        date TEXT NOT NULL,
        time TEXT NOT NULL,
        description TEXT NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0,
        notes TEXT
      )
    ''');

    // Seed Initial Data for Demo
    await _seedData(db);
  }

  Future<void> _seedData(Database db) async {
    // Seed Bookings
    await db.insert('bookings', {
      'field_name': 'Gor Badminton Sudirman (Lap 3)',
      'booking_date': '2026-06-01',
      'booking_time': '19:00 - 21:00',
      'sport_type': 'Badminton'
    });

    await db.insert('bookings', {
      'field_name': 'Epicentrum Padel Club (Court 1)',
      'booking_date': '2026-06-03',
      'booking_time': '20:00 - 22:00',
      'sport_type': 'Padel'
    });

    // Seed Partner Requests
    int futsalId = await db.insert('partner_requests', {
      'creator_name': 'Andi Wijaya',
      'sport_type': 'Futsal',
      'match_date': '2026-06-02',
      'match_time': '18:00 - 20:00',
      'venue': 'Vidi Arena Pancoran',
      'slots_needed': 4,
      'distance_km': 1.2
    });

    int basketballId = await db.insert('partner_requests', {
      'creator_name': 'Budi Santoso',
      'sport_type': 'Basketball',
      'match_date': '2026-06-04',
      'match_time': '16:00 - 18:00',
      'venue': 'Gor Grogol Jakarta Barat',
      'slots_needed': 5,
      'distance_km': 3.5
    });

    int padelId = await db.insert('partner_requests', {
      'creator_name': 'Hendri Kurnia',
      'sport_type': 'Padel',
      'match_date': '2026-06-02',
      'match_time': '19:00 - 21:00',
      'venue': 'Epicentrum Padel Club',
      'slots_needed': 2,
      'distance_km': 0.6
    });

    await db.insert('partner_requests', {
      'creator_name': 'Sarah Wijaya',
      'sport_type': 'Tennis',
      'match_date': '2026-06-03',
      'match_time': '08:00 - 10:00',
      'venue': 'Kuningan Tennis Court',
      'slots_needed': 3,
      'distance_km': 1.5
    });

    // Seed Participants
    await db.insert('room_participants', {
      'room_id': futsalId,
      'participant_name': 'Candra Kirana'
    });
    await db.insert('room_participants', {
      'room_id': futsalId,
      'participant_name': 'Dimas Pratama'
    });

    await db.insert('room_participants', {
      'room_id': basketballId,
      'participant_name': 'Eko Prasetyo'
    });

    await db.insert('room_participants', {
      'room_id': padelId,
      'participant_name': 'Gani'
    });

    // Seed Personal Trainings
    await db.insert('personal_trainings', {
      'title': 'Drill Servis Flat & Slice',
      'sport_type': 'Tennis',
      'date': '2026-06-02',
      'time': '07:00 - 08:00',
      'description': 'Latihan mandiri 50x servis flat di deuce court, 50x servis slice di ad court.',
      'is_completed': 1,
      'notes': 'Servis slice sudah mulai konsisten melengkung, tetapi power servis flat masih kurang.'
    });

    await db.insert('personal_trainings', {
      'title': 'Latihan Kaki & Footwork Padel',
      'sport_type': 'Padel',
      'date': '2026-06-03',
      'time': '16:00 - 17:00',
      'description': 'Drill footwork menyamping saat menerima bola pantul kaca belakang.',
      'is_completed': 0,
      'notes': ''
    });

    await db.insert('personal_trainings', {
      'title': 'Stamina & Kelincahan Futsal',
      'sport_type': 'Futsal',
      'date': '2026-06-05',
      'time': '19:00 - 20:00',
      'description': 'Interval running 30 detik sprint + 30 detik jogging, ulangi 10 kali.',
      'is_completed': 0,
      'notes': ''
    });
  }

  // --- BOOKING OPERATIONS ---

  Future<int> insertBooking(Booking booking) async {
    final db = await database;
    return await db.insert('bookings', booking.toMap());
  }

  Future<List<Booking>> getBookings() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('bookings', orderBy: 'id DESC');
    return List.generate(maps.length, (i) => Booking.fromMap(maps[i]));
  }

  Future<int> deleteBooking(int id) async {
    final db = await database;
    return await db.delete('bookings', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateBookingDateTime(int id, String date, String time) async {
    final db = await database;
    return await db.update(
      'bookings',
      {
        'booking_date': date,
        'booking_time': time,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- PARTNER REQUEST (ROOM) OPERATIONS ---

  Future<int> insertPartnerRequest(PartnerRequest request) async {
    final db = await database;
    return await db.insert('partner_requests', request.toMap());
  }

  Future<List<PartnerRequest>> getPartnerRequests() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('partner_requests', orderBy: 'id DESC');
    return List.generate(maps.length, (i) => PartnerRequest.fromMap(maps[i]));
  }

  Future<int> deletePartnerRequest(int id) async {
    final db = await database;
    // Delete associated participants first
    await db.delete('room_participants', where: 'room_id = ?', whereArgs: [id]);
    return await db.delete('partner_requests', where: 'id = ?', whereArgs: [id]);
  }

  // --- ROOM PARTICIPANT OPERATIONS ---

  Future<int> insertParticipant(int roomId, String participantName) async {
    final db = await database;
    return await db.insert('room_participants', {
      'room_id': roomId,
      'participant_name': participantName,
    });
  }

  Future<int> deleteParticipant(int roomId, String participantName) async {
    final db = await database;
    return await db.delete(
      'room_participants',
      where: 'room_id = ? AND participant_name = ?',
      whereArgs: [roomId, participantName],
    );
  }

  Future<List<String>> getParticipantsForRoom(int roomId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'room_participants',
      columns: ['participant_name'],
      where: 'room_id = ?',
      whereArgs: [roomId],
    );
    return List.generate(maps.length, (i) => maps[i]['participant_name'] as String);
  }

  Future<List<PartnerRequest>> getRoomsJoinedByUser(String userName) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT DISTINCT pr.* FROM partner_requests pr
      LEFT JOIN room_participants rp ON pr.id = rp.room_id
      WHERE pr.creator_name = ? OR rp.participant_name = ?
      ORDER BY pr.id DESC
    ''', [userName, userName]);
    return List.generate(maps.length, (i) => PartnerRequest.fromMap(maps[i]));
  }

  // --- PERSONAL TRAINING OPERATIONS ---

  Future<int> insertPersonalTraining(PersonalTraining training) async {
    final db = await database;
    return await db.insert('personal_trainings', training.toMap());
  }

  Future<List<PersonalTraining>> getPersonalTrainings() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('personal_trainings', orderBy: 'date DESC, id DESC');
    return List.generate(maps.length, (i) => PersonalTraining.fromMap(maps[i]));
  }

  Future<int> deletePersonalTraining(int id) async {
    final db = await database;
    return await db.delete('personal_trainings', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updatePersonalTrainingStatus(int id, bool isCompleted) async {
    final db = await database;
    return await db.update(
      'personal_trainings',
      {'is_completed': isCompleted ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updatePersonalTrainingNotes(int id, String notes) async {
    final db = await database;
    return await db.update(
      'personal_trainings',
      {'notes': notes},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
