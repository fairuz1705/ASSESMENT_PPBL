import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:tubesppbl/models/booking_model.dart';
import 'package:tubesppbl/models/partner_model.dart';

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
      version: 1,
      onCreate: _onCreate,
    );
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
        slots_needed INTEGER NOT NULL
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
      'field_name': 'Champion Futsal Kuningan',
      'booking_date': '2026-06-03',
      'booking_time': '20:00 - 22:00',
      'sport_type': 'Futsal'
    });

    // Seed Partner Requests
    await db.insert('partner_requests', {
      'creator_name': 'Andi Wijaya',
      'sport_type': 'Futsal',
      'match_date': '2026-06-02',
      'match_time': '18:00 - 20:00',
      'venue': 'Vidi Arena Pancoran',
      'slots_needed': 3
    });

    await db.insert('partner_requests', {
      'creator_name': 'Budi Santoso',
      'sport_type': 'Basketball',
      'match_date': '2026-06-04',
      'match_time': '16:00 - 18:00',
      'venue': 'Gor Grogol Jakarta Barat',
      'slots_needed': 2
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

  // --- PARTNER REQUEST OPERATIONS ---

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
    return await db.delete('partner_requests', where: 'id = ?', whereArgs: [id]);
  }
}
