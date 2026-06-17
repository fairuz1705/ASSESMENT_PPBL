import 'package:flutter/material.dart';
import 'package:tubesppbl/helpers/database_helper.dart';
import 'package:tubesppbl/helpers/preference_helper.dart';
import 'package:tubesppbl/screens/mabar_screen.dart';
import 'package:tubesppbl/screens/booking_screen.dart';
import 'package:tubesppbl/screens/latihan_screen.dart';
import 'package:tubesppbl/screens/activities_screen.dart';
import 'package:tubesppbl/screens/profile_screen.dart';
import 'package:tubesppbl/screens/form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  bool _isLoading = false;

  // GlobalKeys to trigger refresh/reload on separated stateful screens
  final GlobalKey<MabarScreenState> _mabarKey = GlobalKey<MabarScreenState>();
  final GlobalKey<LatihanScreenState> _latihanKey = GlobalKey<LatihanScreenState>();
  final GlobalKey<ActivitiesScreenState> _activitiesKey = GlobalKey<ActivitiesScreenState>();
  final GlobalKey<ProfileScreenState> _profileKey = GlobalKey<ProfileScreenState>();

  void _refreshAllScreens() {
    // We delay slightly to let states build or run async
    Future.delayed(const Duration(milliseconds: 100), () {
      _mabarKey.currentState?.loadAllData();
      _latihanKey.currentState?.loadAllData();
      _activitiesKey.currentState?.loadAllData();
      _profileKey.currentState?.loadPreferences();
    });
  }

  Future<void> _resetAppDatabase() async {
    setState(() => _isLoading = true);
    
    final db = await DatabaseHelper.instance.database;
    await db.delete('bookings');
    await db.delete('partner_requests');
    await db.delete('room_participants');
    await db.delete('personal_trainings');
    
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

    await PreferenceHelper.setUserName('Pemain Baru');
    await PreferenceHelper.setFavoriteSport('Padel');
    await PreferenceHelper.setUserPhone('081234567890');
    await PreferenceHelper.setUserLevel('Pemula');

    setState(() {
      _isLoading = false;
    });

    _refreshAllScreens();
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return MabarScreen(
          key: _mabarKey,
          onProfilePressed: () {
            setState(() {
              _currentIndex = 4;
            });
          },
        );
      case 1:
        return BookingScreen(
          key: const ValueKey('BookingScreen'),
          onBookingSuccess: () {
            setState(() {
              _currentIndex = 3; // Go to Activities
            });
            _refreshAllScreens();
          },
        );
      case 2:
        return LatihanScreen(
          key: _latihanKey,
          onProfilePressed: () {
            setState(() {
              _currentIndex = 4;
            });
          },
        );
      case 3:
        return ActivitiesScreen(
          key: _activitiesKey,
        );
      case 4:
        return ProfileScreen(
          key: _profileKey,
          onProfileUpdated: () {
            _refreshAllScreens();
          },
          onResetDatabase: () async {
            await _resetAppDatabase();
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Database berhasil direset ke data demo!'),
                  backgroundColor: Colors.teal,
                ),
              );
            }
          },
        );
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.tealAccent))
            : _buildBody(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          _refreshAllScreens();
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: isDark ? const Color(0xFF1E1E2E) : Colors.white,
        selectedItemColor: Colors.tealAccent,
        unselectedItemColor: isDark ? Colors.grey : Colors.grey.shade600,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        unselectedLabelStyle: const TextStyle(fontSize: 10),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore),
            label: 'Mabar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.sports_tennis_outlined),
            activeIcon: Icon(Icons.sports_tennis),
            label: 'Booking',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center_outlined),
            activeIcon: Icon(Icons.fitness_center),
            label: 'Latihan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            activeIcon: Icon(Icons.calendar_month),
            label: 'Aktivitas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
      // Floating Action Button to add matches, bookings or training clinics
      floatingActionButton: _currentIndex == 0 || _currentIndex == 2 || _currentIndex == 3
          ? FloatingActionButton(
              backgroundColor: Colors.tealAccent,
              foregroundColor: const Color(0xFF0F0F1E),
              elevation: 8,
              onPressed: () async {
                // Prefill the corresponding tab based on current screen
                int initialTab = 0; // Default to Mabar creation
                if (_currentIndex == 2) {
                  initialTab = 1; // Default to Latihan creation
                }
                
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => FormScreen(initialTab: initialTab)),
                );
                if (result == true) {
                  _refreshAllScreens();
                }
              },
              child: const Icon(Icons.add, size: 28),
            )
          : null,
    );
  }
}
