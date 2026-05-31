import 'package:flutter/material.dart';
import 'package:tubesppbl/helpers/database_helper.dart';
import 'package:tubesppbl/helpers/preference_helper.dart';
import 'package:tubesppbl/models/booking_model.dart';
import 'package:tubesppbl/models/partner_model.dart';
import 'package:tubesppbl/screens/form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  String _userName = 'Pemain Baru';
  String _favoriteSport = 'Futsal';

  List<Booking> _bookings = [];
  List<PartnerRequest> _partnerRequests = [];
  bool _isLoading = true;
  bool _filterByFavorite = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAllData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);
    
    final userName = await PreferenceHelper.getUserName();
    final favSport = await PreferenceHelper.getFavoriteSport();

    final bookings = await DatabaseHelper.instance.getBookings();
    final partnerReqs = await DatabaseHelper.instance.getPartnerRequests();

    if (!mounted) return;

    setState(() {
      _userName = userName;
      _favoriteSport = favSport;
      _bookings = bookings;
      _partnerRequests = partnerReqs;
      _isLoading = false;
    });
  }

  Future<void> _deleteBooking(int id) async {
    await DatabaseHelper.instance.deleteBooking(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Booking berhasil dihapus'),
        backgroundColor: Colors.redAccent,
      ),
    );
    _loadAllData();
  }

  Future<void> _deletePartnerRequest(int id) async {
    await DatabaseHelper.instance.deletePartnerRequest(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Postingan partner berhasil dihapus'),
        backgroundColor: Colors.redAccent,
      ),
    );
    _loadAllData();
  }

  void _showPreferenceDialog() {
    final nameController = TextEditingController(text: _userName);
    String selectedSport = _favoriteSport;
    final sportsList = ['Futsal', 'Badminton', 'Basketball', 'Tennis', 'Volleyball'];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E2E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Edit Profil & Preferensi',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: StatefulBuilder(
            builder: (context, setDialogState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nama Pemain',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: nameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Masukkan nama Anda',
                      hintStyle: const TextStyle(color: Colors.white30),
                      filled: true,
                      fillColor: const Color(0xFF2A2B3D),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: const Icon(Icons.person, color: Colors.tealAccent),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Olahraga Favorit (Filter)',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2B3D),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedSport,
                        dropdownColor: const Color(0xFF1E1E2E),
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                        icon: const Icon(Icons.arrow_drop_down, color: Colors.tealAccent),
                        isExpanded: true,
                        items: sportsList.map((String sport) {
                          return DropdownMenuItem<String>(
                            value: sport,
                            child: Text(sport),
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
                ],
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
                
                await PreferenceHelper.setUserName(newName);
                await PreferenceHelper.setFavoriteSport(selectedSport);
                
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
                
                _loadAllData();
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
      case 'futsal':
        return '⚽';
      case 'badminton':
        return '🏸';
      case 'basketball':
        return '🏀';
      case 'tennis':
        return '🎾';
      case 'volleyball':
        return '🏐';
      default:
        return '🏃';
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredBookings = _filterByFavorite
        ? _bookings.where((b) => b.sportType.toLowerCase() == _favoriteSport.toLowerCase()).toList()
        : _bookings;

    final filteredPartners = _filterByFavorite
        ? _partnerRequests.where((p) => p.sportType.toLowerCase() == _favoriteSport.toLowerCase()).toList()
        : _partnerRequests;

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1E),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0D9488), Color(0xFF111827)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0D9488).withAlpha(76), // 0.3 * 255
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    )
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.tealAccent.withAlpha(38), // 0.15 * 255
                      child: Text(
                        _getSportEmoji(_favoriteSport),
                        style: const TextStyle(fontSize: 32),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Selamat Datang Kembali!',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _userName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.tealAccent.withAlpha(38),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _getSportEmoji(_favoriteSport),
                                  style: const TextStyle(fontSize: 10),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _favoriteSport,
                                  style: const TextStyle(
                                    color: Colors.tealAccent,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.tealAccent),
                      onPressed: _showPreferenceDialog,
                      tooltip: 'Edit Preferensi',
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Aktivitas Olahraga',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  FilterChip(
                    label: Text(
                      'Sesuai Minat (${_getSportEmoji(_favoriteSport)})',
                      style: TextStyle(
                        color: _filterByFavorite ? const Color(0xFF0F0F1E) : Colors.tealAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                    selected: _filterByFavorite,
                    selectedColor: Colors.tealAccent,
                    backgroundColor: const Color(0xFF1E1E2E),
                    checkmarkColor: const Color(0xFF0F0F1E),
                    onSelected: (bool selected) {
                      setState(() {
                        _filterByFavorite = selected;
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2E),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: const Color(0xFF0D9488),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: Colors.grey,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                tabs: const [
                  Tab(text: 'Booking Lapangan'),
                  Tab(text: 'Cari Partner'),
                ],
              ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Colors.tealAccent))
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _buildBookingTab(filteredBookings),
                        _buildPartnerTab(filteredPartners),
                      ],
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.tealAccent,
        foregroundColor: const Color(0xFF0F0F1E),
        elevation: 8,
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FormScreen()),
          );
          if (result == true) {
            _loadAllData();
          }
        },
        child: const Icon(Icons.add, size: 30),
      ),
    );
  }

  Widget _buildBookingTab(List<Booking> bookings) {
    if (bookings.isEmpty) {
      return _buildEmptyState(
        'Belum ada booking lapangan.',
        'Klik tombol + di bawah untuk memesan lapangan olahraga pertama Anda.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 80),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        return Card(
          color: const Color(0xFF1E1E2E),
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF2A2B3D),
              child: Text(
                _getSportEmoji(booking.sportType),
                style: const TextStyle(fontSize: 20),
              ),
            ),
            title: Text(
              booking.fieldName,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(booking.bookingDate, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(booking.bookingTime, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  ],
                ),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () {
                if (booking.id != null) {
                  _deleteBooking(booking.id!);
                }
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildPartnerTab(List<PartnerRequest> requests) {
    if (requests.isEmpty) {
      return _buildEmptyState(
        'Tidak ada postingan cari partner.',
        'Klik tombol + di bawah untuk mencari teman mabar baru!',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 80),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final req = requests[index];
        return Card(
          color: const Color(0xFF1E1E2E),
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.teal.withAlpha(38),
                          child: Text(
                            _getSportEmoji(req.sportType),
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          req.creatorName,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.amber.withAlpha(38),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Butuh ${req.slotsNeeded} Orang',
                        style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 11),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Mabar ${req.sportType} di ${req.venue}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(req.matchDate, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                    const SizedBox(width: 16),
                    const Icon(Icons.access_time, size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(req.matchTime, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  ],
                ),
                const Divider(color: Colors.white10, height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.group_add, size: 16, color: Colors.tealAccent),
                      label: const Text('Gabung Mabar', style: TextStyle(color: Colors.tealAccent)),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Anda bergabung dengan tim ${req.creatorName}!'),
                            backgroundColor: Colors.teal,
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                      onPressed: () {
                        if (req.id != null) {
                          _deletePartnerRequest(req.id!);
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(String title, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.sports_soccer_outlined,
            size: 80,
            color: Colors.white.withAlpha(25),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
