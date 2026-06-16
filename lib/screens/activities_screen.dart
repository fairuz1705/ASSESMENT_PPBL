import 'package:flutter/material.dart';
import 'package:tubesppbl/helpers/database_helper.dart';
import 'package:tubesppbl/helpers/preference_helper.dart';
import 'package:tubesppbl/models/booking_model.dart';
import 'package:tubesppbl/models/partner_model.dart';

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key});

  @override
  State<ActivitiesScreen> createState() => ActivitiesScreenState();
}

class ActivitiesScreenState extends State<ActivitiesScreen> {
  String _userName = 'Pemain Baru';
  String _favoriteSport = 'Padel';
  List<Booking> _bookings = [];
  List<PartnerRequest> _myMatchRooms = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    loadAllData();
  }

  Future<void> loadAllData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    final userName = await PreferenceHelper.getUserName();
    final favSport = await PreferenceHelper.getFavoriteSport();
    final bookings = await DatabaseHelper.instance.getBookings();
    
    // Fetch rooms (matches) the user joined or created
    final myMatches = await DatabaseHelper.instance.getRoomsJoinedByUser(userName);

    if (!mounted) return;
    setState(() {
      _userName = userName;
      _favoriteSport = favSport;
      _bookings = bookings;
      _myMatchRooms = myMatches;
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
    loadAllData();
  }

  Future<void> _leaveMatchRoom(int roomId) async {
    await DatabaseHelper.instance.deleteParticipant(roomId, _userName);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Anda keluar dari room mabar'),
        backgroundColor: Colors.blueGrey,
      ),
    );
    loadAllData();
  }

  Future<void> _deletePartnerRequest(int id) async {
    await DatabaseHelper.instance.deletePartnerRequest(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Room mabar berhasil dihapus'),
        backgroundColor: Colors.redAccent,
      ),
    );
    loadAllData();
  }

  Future<void> _showEditBookingDialog(Booking booking) async {
    final List<String> timeSlots = [
      '08:00 - 10:00',
      '10:00 - 12:00',
      '14:00 - 16:00',
      '16:00 - 18:00',
      '18:00 - 20:00',
      '20:00 - 22:00',
    ];

    // Prefill the currently booked date
    DateTime selectedDate = DateTime.tryParse(booking.bookingDate) ?? DateTime.now();
    // Prefill the currently booked time slot if it matches the standard list, else null
    String? selectedTimeSlot = timeSlots.contains(booking.bookingTime) ? booking.bookingTime : null;

    Set<String> getMockBookedSlots(DateTime date) {
      final Set<String> booked = {};
      final day = date.day;
      if (day % 2 == 0) {
        booked.add(timeSlots[1]); // 10:00-12:00
        booked.add(timeSlots[4]); // 18:00-20:00
      } else {
        booked.add(timeSlots[0]); // 08:00-10:00
        booked.add(timeSlots[5]); // 20:00-22:00
      }
      return booked;
    }

    Set<String> bookedSlots = getMockBookedSlots(selectedDate);

    // If the currently saved booking matches this date and slot, we should treat it as available for editing (not blocked)
    final String formattedInitial = "${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}";
    if (formattedInitial == booking.bookingDate) {
      bookedSlots.remove(booking.bookingTime);
    }

    await showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E2E),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Edit Jadwal Booking',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.grey),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    booking.fieldName,
                    style: const TextStyle(color: Colors.tealAccent, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  
                  // Date Selection Button
                  const Text('Tanggal Main', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () async {
                      final DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime.now().subtract(const Duration(days: 30)),
                        lastDate: DateTime.now().add(const Duration(days: 90)),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: const ColorScheme.dark(
                                primary: Color(0xFF0D9488),
                                onPrimary: Colors.white,
                                surface: Color(0xFF1E1E2E),
                                onSurface: Colors.white,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        setModalState(() {
                          selectedDate = picked;
                          // Recalculate booked slots
                          bookedSlots = getMockBookedSlots(selectedDate);
                          
                          // If selected date is the original booking date, keep original slot available
                          final String formattedPicked = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                          if (formattedPicked == booking.bookingDate) {
                            bookedSlots.remove(booking.bookingTime);
                          }

                          // If the current selection is booked on the new date, reset it
                          if (selectedTimeSlot != null && bookedSlots.contains(selectedTimeSlot)) {
                            selectedTimeSlot = null;
                          }
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F0F1E),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, color: Colors.tealAccent, size: 18),
                          const SizedBox(width: 12),
                          Text(
                            "${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}",
                            style: const TextStyle(color: Colors.white, fontSize: 14),
                          ),
                          const Spacer(),
                          const Icon(Icons.arrow_drop_down, color: Colors.grey),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Slot Selection Title
                  const Text(
                    'Ketersediaan Sesi (2 Jam)',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 10),

                  // Slot Selection Grid
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 2.8,
                    ),
                    itemCount: timeSlots.length,
                    itemBuilder: (context, index) {
                      final slot = timeSlots[index];
                      final isBooked = bookedSlots.contains(slot);
                      final isSelected = selectedTimeSlot == slot;

                      return GestureDetector(
                        onTap: isBooked
                            ? null
                            : () {
                                setModalState(() {
                                  selectedTimeSlot = slot;
                                });
                              },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isBooked
                                ? const Color(0xFF141424)
                                : isSelected
                                    ? Colors.tealAccent.withAlpha(38)
                                    : const Color(0xFF0F0F1E),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isBooked
                                  ? Colors.transparent
                                  : isSelected
                                      ? Colors.tealAccent
                                      : Colors.white.withAlpha(10),
                            ),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  slot,
                                  style: TextStyle(
                                    color: isBooked
                                        ? Colors.white24
                                        : isSelected
                                            ? Colors.tealAccent
                                            : Colors.white70,
                                    fontSize: 12,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    decoration: isBooked ? TextDecoration.lineThrough : null,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isBooked ? 'Penuh' : 'Tersedia',
                                  style: TextStyle(
                                    color: isBooked ? Colors.redAccent.withAlpha(150) : Colors.tealAccent,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 32),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.tealAccent,
                        foregroundColor: const Color(0xFF0F0F1E),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        disabledBackgroundColor: Colors.teal.withAlpha(100),
                      ),
                      onPressed: selectedTimeSlot == null
                          ? null
                          : () async {
                              final formattedDate = "${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}";
                              await DatabaseHelper.instance.updateBookingDateTime(
                                booking.id!,
                                formattedDate,
                                selectedTimeSlot!,
                              );
                              if (context.mounted) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Jadwal booking berhasil diubah!'),
                                    backgroundColor: Colors.teal,
                                  ),
                                );
                              }
                              loadAllData();
                            },
                      child: const Text('Simpan Perubahan', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            );
          },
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
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFF0F0F1E),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.tealAccent))
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Jadwal Saya • $_favoriteSport', style: const TextStyle(color: Colors.tealAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                              const Text(
                                'Aktivitas Olahraga',
                                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'Pemain',
                                style: TextStyle(color: Colors.grey, fontSize: 11),
                              ),
                              Text(
                                _userName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Tab bar container (2 tabs)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E2E),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TabBar(
                      indicator: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: const Color(0xFF0D9488),
                      ),
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.grey,
                      labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      isScrollable: false,
                      tabs: const [
                        Tab(text: 'Booking'),
                        Tab(text: 'Mabar'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Expanded(
                    child: TabBarView(
                      children: [
                        // Tab 1: Booked courts list
                        _bookings.isEmpty
                            ? _buildEmptyState(
                                Icons.payments_outlined,
                                'Belum ada booking lapangan.',
                                'Anda belum menyewa lapangan olahraga. Buka tab Booking untuk memesan lapangan terdekat.',
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                itemCount: _bookings.length,
                                itemBuilder: (context, index) {
                                  final booking = _bookings[index];
                                  return Dismissible(
                                    key: Key(booking.id.toString()),
                                    direction: DismissDirection.endToStart,
                                    background: Container(
                                      alignment: Alignment.centerRight,
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.only(right: 20.0),
                                      decoration: BoxDecoration(
                                        color: Colors.redAccent.withAlpha(40),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: Colors.redAccent.withAlpha(80)),
                                      ),
                                      child: const Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          Text(
                                            'Geser untuk Hapus',
                                            style: TextStyle(color: Colors.redAccent, fontSize: 11, fontWeight: FontWeight.bold),
                                          ),
                                          SizedBox(width: 8),
                                          Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                        ],
                                      ),
                                    ),
                                    confirmDismiss: (direction) async {
                                      return await showDialog<bool>(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          backgroundColor: const Color(0xFF1E1E2E),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                          title: const Text('Batalkan Booking', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                          content: const Text('Apakah Anda yakin ingin menghapus booking lapangan ini?', style: TextStyle(color: Colors.grey, fontSize: 13)),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(context, false),
                                              child: const Text('Kembali', style: TextStyle(color: Colors.grey)),
                                            ),
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.redAccent,
                                                foregroundColor: Colors.white,
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                              ),
                                              onPressed: () => Navigator.pop(context, true),
                                              child: const Text('Hapus', style: TextStyle(fontWeight: FontWeight.bold)),
                                            ),
                                          ],
                                        ),
                                      ) ?? false;
                                    },
                                    onDismissed: (direction) {
                                      if (booking.id != null) {
                                        _deleteBooking(booking.id!);
                                      }
                                    },
                                    child: Card(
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
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                                        ),
                                        subtitle: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
                                                const SizedBox(width: 4),
                                                Text(booking.bookingDate, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                              ],
                                            ),
                                            const SizedBox(height: 2),
                                            Row(
                                              children: [
                                                const Icon(Icons.access_time, size: 12, color: Colors.grey),
                                                const SizedBox(width: 4),
                                                Text(booking.bookingTime, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                              ],
                                            ),
                                          ],
                                        ),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.edit_outlined, color: Colors.tealAccent, size: 20),
                                              tooltip: 'Edit Jadwal Booking',
                                              onPressed: () => _showEditBookingDialog(booking),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                              onPressed: () {
                                                if (booking.id != null) {
                                                  _deleteBooking(booking.id!);
                                                }
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                              
                        // Tab 2: Joined or created match rooms
                        _myMatchRooms.isEmpty
                            ? _buildEmptyState(
                                Icons.group_work_outlined,
                                'Belum ada mabar terdaftar.',
                                'Anda belum membuat atau bergabung dengan room mabar mana pun. Cari mabar di feed Mabar!',
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                itemCount: _myMatchRooms.length,
                                itemBuilder: (context, index) {
                                  final req = _myMatchRooms[index];
                                  final isCreator = req.creatorName == _userName;
                                  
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
                                                  Text(
                                                    _getSportEmoji(req.sportType),
                                                    style: const TextStyle(fontSize: 18),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    'Mabar ${req.sportType}',
                                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                                                  ),
                                                ],
                                              ),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: isCreator 
                                                      ? Colors.teal.withAlpha(38)
                                                      : Colors.blue.withAlpha(38),
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  isCreator ? 'Host (Anda)' : 'Peserta',
                                                  style: TextStyle(
                                                    color: isCreator ? Colors.tealAccent : Colors.blueAccent, 
                                                    fontWeight: FontWeight.bold, 
                                                    fontSize: 10,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const Divider(color: Colors.white10, height: 20),
                                          Text(
                                            req.venue,
                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
                                              const SizedBox(width: 4),
                                              Text(req.matchDate, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                              const SizedBox(width: 12),
                                              const Icon(Icons.access_time, size: 12, color: Colors.grey),
                                              const SizedBox(width: 4),
                                              Text(req.matchTime, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Dibutuhkan: ${req.slotsNeeded} orang',
                                                style: const TextStyle(color: Colors.grey, fontSize: 11),
                                              ),
                                              if (isCreator) ...[
                                                TextButton.icon(
                                                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(50, 30)),
                                                  icon: const Icon(Icons.delete, color: Colors.redAccent, size: 16),
                                                  label: const Text('Batal Mabar', style: TextStyle(color: Colors.redAccent, fontSize: 12)),
                                                  onPressed: () {
                                                    if (req.id != null) {
                                                      _deletePartnerRequest(req.id!);
                                                    }
                                                  },
                                                )
                                              ] else ...[
                                                TextButton.icon(
                                                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(50, 30)),
                                                  icon: const Icon(Icons.logout, color: Colors.redAccent, size: 16),
                                                  label: const Text('Keluar', style: TextStyle(color: Colors.redAccent, fontSize: 12)),
                                                  onPressed: () {
                                                    if (req.id != null) {
                                                      _leaveMatchRoom(req.id!);
                                                    }
                                                  },
                                                )
                                              ]
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),

                      ],
                    ),
                  ),
                ],
              ),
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
