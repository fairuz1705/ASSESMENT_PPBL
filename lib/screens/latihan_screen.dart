import 'package:flutter/material.dart';
import 'package:tubesppbl/helpers/database_helper.dart';
import 'package:tubesppbl/helpers/preference_helper.dart';
import 'package:tubesppbl/models/training_model.dart';
import 'package:confetti/confetti.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:intl/intl.dart';

class LatihanScreen extends StatefulWidget {
  final VoidCallback onProfilePressed;
  const LatihanScreen({super.key, required this.onProfilePressed});

  @override
  State<LatihanScreen> createState() => LatihanScreenState();
}

class LatihanScreenState extends State<LatihanScreen> {
  String _favoriteSport = 'Padel';
  String _userName = 'Pemain Baru';

  List<PersonalTraining> _trainingList = [];
  bool _isLoading = true;

  String _selectedSportFilter = 'Semua';
  String _selectedStatusFilter = 'Semua'; // Semua, Rencana, Selesai
  String _searchQuery = '';

  final List<String> _sportsFilterList = ['Semua', 'Padel', 'Tennis', 'Futsal', 'Sepak Bola', 'Badminton', 'Basketball', 'Volleyball'];
  final List<String> _statusFilterList = ['Semua', 'Rencana', 'Selesai'];

  // Map to store note controllers for inline editing
  final Map<int, TextEditingController> _notesControllers = {};
  final Map<int, bool> _isEditingNotes = {};
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 1));
    loadAllData();
  }

  @override
  void dispose() {
    for (var controller in _notesControllers.values) {
      controller.dispose();
    }
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> loadAllData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    final userName = await PreferenceHelper.getUserName();
    final favSport = await PreferenceHelper.getFavoriteSport();
    final trainings = await DatabaseHelper.instance.getPersonalTrainings();

    // Clear old controllers
    for (var controller in _notesControllers.values) {
      controller.dispose();
    }
    _notesControllers.clear();
    _isEditingNotes.clear();

    // Init controllers for seeded notes
    for (var item in trainings) {
      if (item.id != null) {
        _notesControllers[item.id!] = TextEditingController(text: item.notes ?? '');
        _isEditingNotes[item.id!] = false;
      }
    }

    if (!mounted) return;
    setState(() {
      _userName = userName;
      _favoriteSport = favSport;
      _trainingList = trainings;
      _isLoading = false;
    });
  }

  Future<void> _toggleCompletion(PersonalTraining training) async {
    final newStatus = !training.isCompleted;
    await DatabaseHelper.instance.updatePersonalTrainingStatus(training.id!, newStatus);
    if (newStatus) {
      _confettiController.play();
    }
    loadAllData();
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  Future<void> _saveNotes(int id) async {
    final noteText = _notesControllers[id]?.text.trim() ?? '';
    await DatabaseHelper.instance.updatePersonalTrainingNotes(id, noteText);
    setState(() {
      _isEditingNotes[id] = false;
    });
    loadAllData();
  }

  Future<void> _deleteTraining(int id) async {
    await DatabaseHelper.instance.deletePersonalTraining(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Jadwal latihan berhasil dihapus'),
        backgroundColor: Colors.redAccent,
      ),
    );
    loadAllData();
  }

  String _getSportEmoji(String sport) {
    switch (sport.toLowerCase()) {
      case 'padel':
      case 'tennis':
        return '🎾';
      case 'futsal':
      case 'sepak bola':
        return '⚽';
      case 'badminton':
        return '🏸';
      case 'basketball':
        return '🏀';
      case 'volleyball':
        return '🏐';
      default:
        return '🏃';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Calculate progress stats
    final totalSessions = _trainingList.length;
    final completedSessions = _trainingList.where((t) => t.isCompleted).length;
    final progressPercent = totalSessions > 0 ? (completedSessions / totalSessions) : 0.0;

    // Filter list
    List<PersonalTraining> filteredList = _trainingList.where((item) {
      final matchesSport = _selectedSportFilter == 'Semua' ||
          item.sportType.toLowerCase() == _selectedSportFilter.toLowerCase();
      
      final matchesStatus = _selectedStatusFilter == 'Semua' ||
          (_selectedStatusFilter == 'Selesai' && item.isCompleted) ||
          (_selectedStatusFilter == 'Rencana' && !item.isCompleted);

      final matchesSearch = item.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (item.notes ?? '').toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.sportType.toLowerCase().contains(_searchQuery.toLowerCase());

      return matchesSport && matchesStatus && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          _isLoading
              ? const Center(child: CircularProgressIndicator(color: Colors.tealAccent))
              : Column(
                  children: [
                                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Personal Coaching • $_favoriteSport', style: const TextStyle(color: Colors.tealAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                          Text(
                            'Halo, $_userName',
                            style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: widget.onProfilePressed,
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.tealAccent.withAlpha(38),
                          child: Text(_getSportEmoji(_favoriteSport), style: const TextStyle(fontSize: 20)),
                        ),
                      )
                    ],
                  ),
                ),
                
                // Motivation Progress Summary Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0D9488), Color(0xFF0284C7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0D9488).withAlpha(50),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Progres Latihan',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black26,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${(progressPercent * 100).toInt()}% Selesai',
                                style: const TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$completedSessions dari $totalSessions rencana latihan selesai',
                          style: const TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        const SizedBox(height: 12),
                        LinearPercentIndicator(
                          lineHeight: 8.0,
                          percent: progressPercent,
                          backgroundColor: Colors.white24,
                          progressColor: Colors.tealAccent,
                          barRadius: const Radius.circular(10),
                          padding: EdgeInsets.zero,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          progressPercent >= 1.0 && totalSessions > 0
                              ? '🎉 Luar biasa! Semua latihan hari ini sudah selesai.'
                              : '🔥 Tetap konsisten! Ikuti terus program latihan Anda.',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Search Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Container(
                    height: 45,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: isDark ? null : [
                        BoxShadow(
                          color: Colors.black.withAlpha(15),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        )
                      ],
                    ),
                    child: TextField(
                      onChanged: (val) {
                        setState(() {
                          _searchQuery = val;
                        });
                      },
                      style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Cari program latihan atau catatan...',
                        hintStyle: TextStyle(color: isDark ? Colors.white30 : Colors.black45, fontSize: 13),
                        prefixIcon: const Icon(Icons.search, color: Colors.grey, size: 20),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Status Filter Chips (Rencana, Selesai)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: _statusFilterList.map((status) {
                      final isSelected = _selectedStatusFilter == status;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(
                            status,
                            style: TextStyle(
                              color: isSelected 
                                  ? (isDark ? const Color(0xFF0F0F1E) : Colors.white) 
                                  : (isDark ? Colors.white : Colors.black87),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: isDark ? Colors.tealAccent : const Color(0xFF0D9488),
                          backgroundColor: isDark ? const Color(0xFF1E1E2E) : Colors.white,
                          checkmarkColor: Colors.transparent,
                          side: BorderSide(
                            color: isSelected 
                                ? Colors.transparent 
                                : (isDark ? Colors.white.withAlpha(10) : Colors.grey.shade300),
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _selectedStatusFilter = status;
                              });
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),

                // Sport Filter Chips
                SizedBox(
                  height: 38,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _sportsFilterList.length,
                    itemBuilder: (context, index) {
                      final sport = _sportsFilterList[index];
                      final isSelected = _selectedSportFilter == sport;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(
                            sport == 'Semua' ? 'Semua Sport' : '${_getSportEmoji(sport)} $sport',
                            style: TextStyle(
                              color: isSelected 
                                  ? (isDark ? const Color(0xFF0F0F1E) : Colors.white) 
                                  : (isDark ? Colors.white : Colors.black87),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: isDark ? Colors.tealAccent : const Color(0xFF0D9488),
                          backgroundColor: isDark ? const Color(0xFF1E1E2E) : Colors.white,
                          checkmarkColor: Colors.transparent,
                          side: BorderSide(
                            color: isSelected 
                                ? Colors.transparent 
                                : (isDark ? Colors.white.withAlpha(10) : Colors.grey.shade300),
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _selectedSportFilter = sport;
                              });
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),

                // Exercises Planner List
                Expanded(
                  child: filteredList.isEmpty
                      ? _buildEmptyState(
                          Icons.assignment_outlined,
                          'Tidak ada program latihan ditemukan.',
                          'Tambahkan jadwal rencana latihan mandiri atau program latihan dari pelatih Anda menggunakan tombol +.',
                        )
                      : RefreshIndicator(
                          color: isDark ? Colors.tealAccent : const Color(0xFF0D9488),
                          backgroundColor: isDark ? const Color(0xFF1E1E2E) : Colors.white,
                          onRefresh: loadAllData,
                          child: ListView.builder(
                            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 80),
                            itemCount: filteredList.length,
                            itemBuilder: (context, index) {
                              final item = filteredList[index];
                              final isCompleted = item.isCompleted;
                              final notesCtrl = _notesControllers[item.id!];
                              final isEditingNote = _isEditingNotes[item.id!] ?? false;

                              return Card(
                                color: isCompleted 
                                    ? (isDark ? const Color(0xFF141424) : Colors.grey.shade200) 
                                    : (isDark ? const Color(0xFF1E1E2E) : Colors.white),
                                elevation: isDark ? 0 : 2,
                                shadowColor: Colors.black.withAlpha(50),
                                margin: const EdgeInsets.only(bottom: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(
                                    color: isCompleted
                                        ? Colors.teal.withAlpha(50)
                                        : (isDark ? Colors.white.withAlpha(10) : Colors.black.withAlpha(10)),
                                    width: 1.5,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Card Top Row: Checkbox, Title, Sport Emoji, Delete
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Transform.scale(
                                            scale: 1.2,
                                            child: Checkbox(
                                              value: isCompleted,
                                              activeColor: Colors.tealAccent,
                                              checkColor: const Color(0xFF0F0F1E),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              side: BorderSide(
                                                color: isCompleted ? Colors.tealAccent : Colors.grey,
                                                width: 1.5,
                                              ),
                                              onChanged: (bool? val) {
                                                _toggleCompletion(item);
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  item.title,
                                                  style: TextStyle(
                                                    color: isCompleted 
                                                        ? (isDark ? Colors.white30 : Colors.black38) 
                                                        : (isDark ? Colors.white : Colors.black87),
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 15,
                                                    decoration: isCompleted ? TextDecoration.lineThrough : null,
                                                  ),
                                                ),
                                                Text(
                                                  '${_getSportEmoji(item.sportType)} ${item.sportType}',
                                                  style: TextStyle(
                                                    color: isCompleted 
                                                        ? (isDark ? Colors.white24 : Colors.black38) 
                                                        : (isDark ? Colors.tealAccent : const Color(0xFF0D9488)),
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                            onPressed: () {
                                              if (item.id != null) {
                                                _deleteTraining(item.id!);
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                      const Divider(color: Colors.white10, height: 20),

                                      // Time and Reminder
                                      Row(
                                        children: [
                                          const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
                                          const SizedBox(width: 4),
                                          Text(
                                            _formatDate(item.date),
                                            style: TextStyle(
                                              color: isCompleted 
                                                  ? (isDark ? Colors.white24 : Colors.black38) 
                                                  : (isDark ? Colors.white70 : Colors.black54),
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          const Icon(Icons.access_time, size: 12, color: Colors.grey),
                                          const SizedBox(width: 4),
                                          Text(
                                            item.time,
                                            style: TextStyle(
                                              color: isCompleted 
                                                  ? (isDark ? Colors.white24 : Colors.black38) 
                                                  : (isDark ? Colors.white70 : Colors.black54),
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
 
                                      // Program Details (Description)
                                      Text(
                                        item.description,
                                        style: TextStyle(
                                          color: isCompleted 
                                              ? (isDark ? Colors.white24 : Colors.black38) 
                                              : (isDark ? Colors.grey.shade300 : Colors.black87),
                                          fontSize: 12,
                                          height: 1.4,
                                        ),
                                      ),
                                      const SizedBox(height: 12),

                                      // Notes / Feedback Log Section
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: isCompleted 
                                              ? (isDark ? Colors.black12 : Colors.grey.shade100) 
                                              : (isDark ? const Color(0xFF2A2B3D).withAlpha(150) : Colors.grey.shade100),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  'Catatan & Evaluasi Latihan',
                                                  style: TextStyle(color: isDark ? Colors.grey : Colors.grey.shade600, fontWeight: FontWeight.bold, fontSize: 10),
                                                ),
                                                if (!isEditingNote)
                                                  GestureDetector(
                                                    onTap: () {
                                                      setState(() {
                                                        _isEditingNotes[item.id!] = true;
                                                      });
                                                    },
                                                    child: Text(
                                                      (item.notes ?? '').trim().isEmpty ? 'Tambah Catatan' : 'Edit',
                                                      style: TextStyle(color: isDark ? Colors.tealAccent : const Color(0xFF0D9488), fontSize: 10, fontWeight: FontWeight.bold),
                                                    ),
                                                  )
                                                else
                                                  GestureDetector(
                                                    onTap: () {
                                                      _saveNotes(item.id!);
                                                    },
                                                    child: Text(
                                                      'Simpan',
                                                      style: TextStyle(color: isDark ? Colors.greenAccent : Colors.green.shade700, fontSize: 10, fontWeight: FontWeight.bold),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            if (isEditingNote && notesCtrl != null) ...[
                                              TextField(
                                                controller: notesCtrl,
                                                maxLines: 2,
                                                style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 12),
                                                decoration: InputDecoration(
                                                  hintText: 'Tulis evaluasi (misal: servis masuk 70%, pegangan grip kencang)...',
                                                  hintStyle: TextStyle(color: isDark ? Colors.white30 : Colors.black38, fontSize: 11),
                                                  border: InputBorder.none,
                                                  isDense: true,
                                                  contentPadding: EdgeInsets.zero,
                                                ),
                                              ),
                                            ] else ...[
                                              Text(
                                                (item.notes ?? '').trim().isEmpty
                                                    ? 'Belum ada catatan evaluasi.'
                                                    : item.notes!,
                                                style: TextStyle(
                                                  color: (item.notes ?? '').trim().isEmpty 
                                                      ? (isDark ? Colors.white30 : Colors.black38) 
                                                      : (isDark ? Colors.white70 : Colors.black87),
                                                  fontSize: 12,
                                                  fontStyle: (item.notes ?? '').trim().isEmpty ? FontStyle.italic : FontStyle.normal,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                 ),
              ],
            ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [Colors.tealAccent, Colors.purpleAccent, Colors.redAccent, Colors.orangeAccent, Colors.blueAccent],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: Colors.white.withAlpha(25),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
