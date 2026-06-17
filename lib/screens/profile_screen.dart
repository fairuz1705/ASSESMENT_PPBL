import 'package:flutter/material.dart';
import 'package:tubesppbl/helpers/database_helper.dart';
import 'package:tubesppbl/helpers/preference_helper.dart';
import 'package:tubesppbl/models/training_model.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:tubesppbl/main.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback onProfileUpdated;
  final VoidCallback onResetDatabase;
  const ProfileScreen({super.key, required this.onProfileUpdated, required this.onResetDatabase});

  @override
  State<ProfileScreen> createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  String _userName = 'Pemain Baru';
  String _favoriteSport = 'Padel';
  String _userPhone = '081234567890';
  String _userLevel = 'Pemula';
  bool _isLoading = true;

  List<PersonalTraining> _trainings = [];
  int _completedCount = 0;
  Map<String, int> _sportStats = {};

  @override
  void initState() {
    super.initState();
    loadPreferences();
  }

  Future<void> loadPreferences() async {
    setState(() => _isLoading = true);
    final userName = await PreferenceHelper.getUserName();
    final favSport = await PreferenceHelper.getFavoriteSport();
    final userPhone = await PreferenceHelper.getUserPhone();
    final userLevel = await PreferenceHelper.getUserLevel();
    
    // Fetch trainings for stats
    final trainings = await DatabaseHelper.instance.getPersonalTrainings();
    final completed = trainings.where((t) => t.isCompleted).length;
    
    final Map<String, int> stats = {};
    for (var t in trainings) {
      if (t.isCompleted) {
        stats[t.sportType] = (stats[t.sportType] ?? 0) + 1;
      }
    }

    if (!mounted) return;
    setState(() {
      _userName = userName;
      _favoriteSport = favSport;
      _userPhone = userPhone;
      _userLevel = userLevel;
      _trainings = trainings;
      _completedCount = completed;
      _sportStats = stats;
      _isLoading = false;
    });
  }

  void _showPreferenceDialog() {
    final nameController = TextEditingController(text: _userName);
    final phoneController = TextEditingController(text: _userPhone);
    String selectedSport = _favoriteSport;
    String selectedLevel = _userLevel;
    final sportsList = ['Padel', 'Tennis', 'Futsal', 'Sepak Bola', 'Badminton', 'Basketball', 'Volleyball'];
    final levelsList = ['Pemula', 'Menengah', 'Lanjutan'];

    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E1E2E) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Edit Profil & Preferensi',
            style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold),
          ),
          content: StatefulBuilder(
            builder: (context, setDialogState) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nama Pemain',
                      style: TextStyle(color: isDark ? Colors.grey : Colors.black54, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nameController,
                      style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                      decoration: InputDecoration(
                        hintText: 'Masukkan nama Anda',
                        hintStyle: TextStyle(color: isDark ? Colors.white30 : Colors.black38),
                        filled: true,
                        fillColor: isDark ? const Color(0xFF2A2B3D) : Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: const Icon(Icons.person, color: Colors.tealAccent),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No. Telepon / WhatsApp',
                      style: TextStyle(color: isDark ? Colors.grey : Colors.black54, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: phoneController,
                      style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        hintText: 'Masukkan no HP',
                        hintStyle: TextStyle(color: isDark ? Colors.white30 : Colors.black38),
                        filled: true,
                        fillColor: isDark ? const Color(0xFF2A2B3D) : Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: const Icon(Icons.phone, color: Colors.tealAccent),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Olahraga Favorit',
                      style: TextStyle(color: isDark ? Colors.grey : Colors.black54, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2A2B3D) : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedSport,
                          dropdownColor: isDark ? const Color(0xFF1E1E2E) : Colors.white,
                          style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 16),
                          icon: const Icon(Icons.arrow_drop_down, color: Colors.tealAccent),
                          isExpanded: true,
                          items: sportsList.map((String sport) {
                            return DropdownMenuItem<String>(
                              value: sport,
                              child: Text(sport, style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            if (newValue != null) {
                              setDialogState(() {
                                selectedSport = newValue;
                              });
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Tingkat Kemampuan (Level)',
                      style: TextStyle(color: isDark ? Colors.grey : Colors.black54, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2A2B3D) : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedLevel,
                          dropdownColor: isDark ? const Color(0xFF1E1E2E) : Colors.white,
                          style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 16),
                          icon: const Icon(Icons.arrow_drop_down, color: Colors.tealAccent),
                          isExpanded: true,
                          items: levelsList.map((String level) {
                            return DropdownMenuItem<String>(
                              value: level,
                              child: Text(level, style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            if (newValue != null) {
                              setDialogState(() {
                                selectedLevel = newValue;
                              });
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.tealAccent,
                foregroundColor: const Color(0xFF0F0F1E),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () async {
                final newName = nameController.text.trim().isEmpty 
                    ? 'Pemain Baru' 
                    : nameController.text.trim();
                final newPhone = phoneController.text.trim().isEmpty 
                    ? '081234567890' 
                    : phoneController.text.trim();
                
                await PreferenceHelper.setUserName(newName);
                await PreferenceHelper.setFavoriteSport(selectedSport);
                await PreferenceHelper.setUserPhone(newPhone);
                await PreferenceHelper.setUserLevel(selectedLevel);
                
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
                
                await loadPreferences();
                widget.onProfileUpdated();
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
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
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.tealAccent))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  
                  // Profile Avatar Card
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 55,
                          backgroundColor: Colors.tealAccent.withAlpha(25),
                          child: CircleAvatar(
                            radius: 48,
                            backgroundColor: isDark ? const Color(0xFF1E1E2E) : Colors.white,
                            child: Text(
                              _getSportEmoji(_favoriteSport),
                              style: const TextStyle(fontSize: 48),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 4,
                          child: CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.tealAccent,
                            child: IconButton(
                              icon: const Icon(Icons.edit, size: 14, color: Color(0xFF0F0F1E)),
                              onPressed: _showPreferenceDialog,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Text(
                    _userName,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _getSportEmoji(_favoriteSport),
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Minat: $_favoriteSport',
                        style: TextStyle(color: isDark ? Colors.tealAccent : const Color(0xFF0D9488), fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Level: $_userLevel  •  📞 $_userPhone',
                    style: TextStyle(color: isDark ? Colors.grey : Colors.black54, fontSize: 12),
                  ),
                  const SizedBox(height: 32),
                  
                  // STATS & ACHIEVEMENTS CARD
                  _buildStatsAndAchievementsCard(),
                  const SizedBox(height: 24),
                  
                  // APP SETTINGS CARD
                  _buildSettingsCard(),
                  const SizedBox(height: 24),
                  
                  // Info Box
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: isDark ? null : [
                        BoxShadow(
                          color: Colors.black.withAlpha(15),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.info_outline, color: Colors.tealAccent, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Tentang SportLink Nearby',
                              style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ],
                        ),
                        Divider(color: isDark ? Colors.white10 : Colors.black12, height: 24),
                        _buildInfoBullet('📍', 'Nearby Matches & Clinics', 'Cari mabar dan latihan terdekat berdasarkan jarak terdekat (km).'),
                        const SizedBox(height: 12),
                        _buildInfoBullet('👥', 'Host & Join Schedules', 'Buat atau gabung room mabar dan sesi latihan bersama pelatih berbayar.'),
                        const SizedBox(height: 12),
                        _buildInfoBullet('🏟️', 'Integrated Booking', 'Sewa lapangan terdekat dan bagikan langsung ke komunitas agar slot kosong terisi.'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Reset DB button
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.redAccent.withAlpha(25),
                        foregroundColor: Colors.redAccent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: Colors.redAccent, width: 0.5),
                        ),
                      ),
                      icon: const Icon(Icons.restart_alt),
                      label: const Text(
                        'Reset Database Demo',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (confirmContext) {
                            return AlertDialog(
                              backgroundColor: const Color(0xFF1E1E2E),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              title: const Text('Reset Aplikasi?', style: TextStyle(color: Colors.white)),
                              content: const Text(
                                'Tindakan ini akan menghapus semua data booking, mabar, dan latihan baru Anda, lalu memuat ulang data demo bawaan.',
                                style: TextStyle(color: Colors.white70),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(confirmContext),
                                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                                  onPressed: () async {
                                    Navigator.pop(confirmContext);
                                    widget.onResetDatabase();
                                    // Let parent state update, then load local state
                                    await Future.delayed(const Duration(milliseconds: 500));
                                    loadPreferences();
                                  },
                                  child: const Text('Reset Sekarang', style: TextStyle(color: Colors.white)),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoBullet(String emoji, String title, String desc) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: TextStyle(color: isDark ? Colors.grey : Colors.black54, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsAndAchievementsCard() {
    final hasCompletedOne = _completedCount >= 1;
    final hasCompletedThree = _completedCount >= 3;
    
    final completedFavSportCount = _sportStats[_favoriteSport] ?? 0;
    final hasFavSportBadge = completedFavSportCount >= 2;
    
    final distinctSportsCount = _sportStats.keys.length;
    final hasVersatileBadge = distinctSportsCount >= 2;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bar_chart_outlined, color: Colors.tealAccent, size: 20),
              const SizedBox(width: 8),
              Text(
                'Statistik & Pencapaian',
                style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ],
          ),
          Divider(color: isDark ? Colors.white10 : Colors.black12, height: 24),
          
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatCounter('Total Rencana Latihan', '${_trainings.length}', Colors.grey),
                    const SizedBox(height: 12),
                    _buildStatCounter('Latihan Selesai', '$_completedCount', Colors.tealAccent),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              CircularPercentIndicator(
                radius: 45.0,
                lineWidth: 8.0,
                percent: _trainings.isEmpty ? 0.0 : (_completedCount / _trainings.length).clamp(0.0, 1.0),
                center: Text(
                  _trainings.isEmpty ? '0%' : '${((_completedCount / _trainings.length) * 100).toInt()}%',
                  style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 14),
                ),
                progressColor: Colors.tealAccent,
                backgroundColor: isDark ? Colors.white12 : Colors.grey.shade300,
                circularStrokeCap: CircularStrokeCap.round,
              ),
            ],
          ),
          _buildSportBarChart(),
          const SizedBox(height: 20),

          Text(
            'Medali & Pencapaian Anda',
            style: TextStyle(color: isDark ? Colors.white70 : Colors.black87, fontWeight: FontWeight.bold, fontSize: 12),
          ),
          const SizedBox(height: 10),

          SizedBox(
            height: 100,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildBadgeItem(
                  '🔥', 
                  'Langkah Awal', 
                  'Selesaikan 1 latihan mandiri', 
                  hasCompletedOne,
                  Colors.orangeAccent
                ),
                const SizedBox(width: 12),
                _buildBadgeItem(
                  '🏆', 
                  'Disiplin Tinggi', 
                  'Selesaikan 3 latihan mandiri', 
                  hasCompletedThree,
                  Colors.amberAccent
                ),
                const SizedBox(width: 12),
                _buildBadgeItem(
                  '👑', 
                  'Spesialis $_favoriteSport', 
                  'Selesaikan 2 latihan $_favoriteSport', 
                  hasFavSportBadge,
                  Colors.purpleAccent
                ),
                const SizedBox(width: 12),
                _buildBadgeItem(
                  '⚡', 
                  'Serba Bisa', 
                  'Selesaikan latihan di 2 cabang olahraga berbeda', 
                  hasVersatileBadge,
                  Colors.blueAccent
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCounter(String title, String val, Color valColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Text(
          val,
          style: TextStyle(color: valColor, fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(color: isDark ? Colors.grey : Colors.black54, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildBadgeItem(String emoji, String title, String desc, bool isUnlocked, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              backgroundColor: isDark ? const Color(0xFF1E1E2E) : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: isUnlocked ? color.withAlpha(38) : (isDark ? Colors.white10 : Colors.grey.shade200),
                    child: Text(emoji, style: const TextStyle(fontSize: 32)),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    desc,
                    style: TextStyle(color: isDark ? Colors.grey : Colors.black54, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isUnlocked ? Colors.teal.withAlpha(38) : Colors.red.withAlpha(38),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isUnlocked ? 'Terbuka' : 'Terkunci',
                      style: TextStyle(
                        color: isUnlocked ? Colors.tealAccent : Colors.redAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Tutup', style: TextStyle(color: isDark ? Colors.tealAccent : const Color(0xFF0D9488))),
                ),
              ],
            );
          },
        );
      },
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isUnlocked 
              ? (isDark ? const Color(0xFF2A2B3D) : Colors.grey.shade100) 
              : (isDark ? const Color(0xFF141424) : Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isUnlocked ? color.withAlpha(100) : (isDark ? Colors.white.withAlpha(10) : Colors.black.withAlpha(10)),
            width: 1.5,
          ),
        ),
        child: Opacity(
          opacity: isUnlocked ? 1.0 : 0.4,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(height: 6),
              Text(
                title,
                style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 9, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                isUnlocked ? 'Terbuka' : 'Terkunci',
                style: TextStyle(
                  color: isUnlocked ? Colors.tealAccent : (isDark ? Colors.grey : Colors.black54),
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.settings_outlined, color: Colors.tealAccent, size: 20),
              const SizedBox(width: 8),
              Text(
                'Pengaturan Aplikasi',
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          Divider(color: isDark ? Colors.white10 : Colors.black12, height: 24),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Mode Gelap (Dark Mode)',
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              isDark ? 'Menggunakan tampilan gelap' : 'Menggunakan tampilan terang',
              style: TextStyle(
                color: isDark ? Colors.grey : Colors.black54,
                fontSize: 11,
              ),
            ),
            value: isDark,
            activeThumbColor: Colors.tealAccent,
            onChanged: (bool value) {
              SportLinkApp.of(context)?.toggleTheme(value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSportBarChart() {
    final sports = ['Padel', 'Tennis', 'Futsal', 'Badminton'];
    final colors = [Colors.tealAccent, Colors.blueAccent, Colors.orangeAccent, Colors.purpleAccent];
    
    List<BarChartGroupData> barGroups = [];
    double maxVal = 1.0;
    
    for (int i = 0; i < sports.length; i++) {
      final sport = sports[i];
      final count = _sportStats[sport] ?? 0;
      if (count > maxVal) {
        maxVal = count.toDouble();
      }
      
      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: count.toDouble(),
              color: colors[i % colors.length],
              width: 14,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
              backDrawRodData: BackgroundBarChartRodData(
                show: true,
                toY: maxVal + 1,
                color: Colors.white.withAlpha(10),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        const Text(
          'Grafik Latihan Selesai per Olahraga',
          style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 12),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 130,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxVal + 1,
              barTouchData: BarTouchData(enabled: false),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (double value, TitleMeta meta) {
                      final idx = value.toInt();
                      if (idx >= 0 && idx < sports.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 6.0),
                          child: Text(
                            sports[idx],
                            style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        );
                      }
                      return const Text('');
                    },
                    reservedSize: 24,
                  ),
                ),
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              barGroups: barGroups,
            ),
          ),
        ),
      ],
    );
  }
}
