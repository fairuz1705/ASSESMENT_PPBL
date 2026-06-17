import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:tubesppbl/helpers/database_helper.dart';
import 'package:tubesppbl/helpers/preference_helper.dart';
import 'package:tubesppbl/helpers/venue_data.dart';
import 'package:tubesppbl/models/booking_model.dart';
import 'package:tubesppbl/screens/form_screen.dart';
import 'package:tubesppbl/widgets/court_layout_selector.dart';
import 'package:tubesppbl/widgets/slide_to_confirm.dart';

class VenueDetailScreen extends StatefulWidget {
  final Venue venue;
  const VenueDetailScreen({super.key, required this.venue});

  @override
  State<VenueDetailScreen> createState() => _VenueDetailScreenState();
}

class _VenueDetailScreenState extends State<VenueDetailScreen> {
  late DateTime _selectedDate;
  String? _selectedTime;
  late String _selectedSport;
  String _userName = 'Pemain Baru';
  String _favSport = 'Padel';
  int _selectedCourt = 1;

  final List<String> _timeSlots = [
    '08:00 - 10:00',
    '10:00 - 12:00',
    '14:00 - 16:00',
    '16:00 - 18:00',
    '18:00 - 20:00',
    '20:00 - 22:00',
  ];

  // Mock booked slots for different dates (just to make the interface look active)
  final Set<String> _mockBookedSlots = {};

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _selectedSport = widget.venue.sports.first;
    _generateMockBookings();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final name = await PreferenceHelper.getUserName();
    final sport = await PreferenceHelper.getFavoriteSport();
    if (mounted) {
      setState(() {
        _userName = name;
        _favSport = sport;
        if (widget.venue.sports.contains(sport)) {
          _selectedSport = sport;
        }
      });
    }
  }

  void _generateMockBookings() {
    _mockBookedSlots.clear();
    // Deterministic mock bookings based on date day and venue id
    final day = _selectedDate.day;
    if (day % 2 == 0) {
      _mockBookedSlots.add(_timeSlots[1]); // 10:00-12:00
      _mockBookedSlots.add(_timeSlots[4]); // 18:00-20:00
    } else {
      _mockBookedSlots.add(_timeSlots[0]); // 08:00-10:00
      _mockBookedSlots.add(_timeSlots[5]); // 20:00-22:00
    }
  }

  String _formatDateString(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  IconData _getFacilityIcon(String facility) {
    switch (facility.toLowerCase()) {
      case 'shower':
        return Icons.shower_outlined;
      case 'locker room':
      case 'locker':
        return Icons.lock_outline;
      case 'racket rental':
        return Icons.sports_tennis;
      case 'cafe':
        return Icons.local_cafe_outlined;
      case 'wifi':
        return Icons.wifi;
      case 'parking':
      case 'parking space':
        return Icons.local_parking_outlined;
      case 'ball boy':
        return Icons.sports_baseball_outlined;
      case 'floodlights':
        return Icons.lightbulb_outline;
      case 'fifa turf':
        return Icons.grass;
      case 'canteen':
        return Icons.restaurant_menu;
      case 'racket stringing':
        return Icons.build_outlined;
      case 'international standard':
        return Icons.emoji_events_outlined;
      case 'spectator stand':
        return Icons.chair_alt_outlined;
      default:
        return Icons.check_circle_outline;
    }
  }

  String _getSportEmoji(String sport) {
    switch (sport.toLowerCase()) {
      case 'futsal':
      case 'sepak bola':
        return '⚽';
      case 'badminton':
        return '🏸';
      case 'basketball':
        return '🏀';
      case 'tennis':
      case 'padel':
        return '🎾';
      case 'volleyball':
        return '🏐';
      default:
        return '🏃';
    }
  }

  void _bookCourt() async {
    if (_selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih waktu booking terlebih dahulu'),
          backgroundColor: Colors.amber,
        ),
      );
      return;
    }

    final booking = Booking(
      fieldName: "${widget.venue.name} - Lapangan $_selectedCourt ($_selectedSport)",
      bookingDate: _formatDateString(_selectedDate),
      bookingTime: _selectedTime!,
      sportType: _selectedSport,
    );

    await DatabaseHelper.instance.insertBooking(booking);

    _showSuccessDialog(booking);
  }

  void _showSuccessDialog(Booking booking) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E1E2E) : Colors.white;
    final mainText = isDark ? Colors.white : Colors.black87;
    final subText = isDark ? Colors.grey : Colors.black54;
    final white70OrBlack87 = isDark ? Colors.white70 : Colors.black87;
    final white10OrBlack12 = isDark ? Colors.white10 : Colors.black12;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle, color: isDark ? Colors.tealAccent : const Color(0xFF0D9488), size: 70),
              const SizedBox(height: 16),
              Text(
                'Booking Berhasil!',
                style: TextStyle(color: mainText, fontWeight: FontWeight.bold, fontSize: 22),
              ),
              const SizedBox(height: 8),
              Text(
                'Anda telah memesan lapangan di ${widget.venue.name}.',
                textAlign: TextAlign.center,
                style: TextStyle(color: subText, fontSize: 14),
              ),
              Divider(color: white10OrBlack12, height: 24),
              _buildDetailRow(Icons.sports_tennis, 'Olahraga', booking.sportType),
              const SizedBox(height: 8),
              _buildDetailRow(Icons.calendar_today, 'Tanggal', booking.bookingDate),
              const SizedBox(height: 8),
              _buildDetailRow(Icons.access_time, 'Waktu', booking.bookingTime),
              Divider(color: white10OrBlack12, height: 24),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.teal.withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.teal.withAlpha(50)),
                ),
                child: Column(
                  children: [
                    Text(
                      'Butuh Lawan atau Teman Main?',
                      style: TextStyle(color: isDark ? Colors.tealAccent : const Color(0xFF0D9488), fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Buka room mabar untuk slot kosong Anda agar pemain lain di sekitar bisa bergabung!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: white70OrBlack87, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.spaceBetween,
          actionsPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext); // Close Dialog
                Navigator.pop(context, true); // Pop detail screen with reload trigger
              },
              child: Text('Nanti Saja', style: TextStyle(color: subText)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? Colors.tealAccent : const Color(0xFF0D9488),
                foregroundColor: isDark ? const Color(0xFF0F0F1E) : Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                Navigator.pop(dialogContext); // Close Dialog
                Navigator.pop(context, true); // Pop detail screen first
                
                // Navigate to FormScreen with parameters prefilled
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FormScreen(
                      prefilledVenue: widget.venue.name,
                      prefilledSport: _selectedSport,
                      prefilledDate: booking.bookingDate,
                      prefilledTime: booking.bookingTime,
                      initialTab: 0, // Directly open "Cari Partner" tab
                    ),
                  ),
                );
              },
              child: const Text('Buka Room Mabar', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mainText = isDark ? Colors.white : Colors.black87;
    final subText = isDark ? Colors.grey : Colors.black54;

    return Row(
      children: [
        Icon(icon, size: 16, color: isDark ? Colors.tealAccent : const Color(0xFF0D9488)),
        const SizedBox(width: 8),
        Text('$label:', style: TextStyle(color: subText, fontSize: 13)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: TextStyle(color: mainText, fontWeight: FontWeight.bold, fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;
    final cardBg = isDark ? const Color(0xFF1E1E2E) : Colors.white;
    final mainText = isDark ? Colors.white : Colors.black87;
    final subText = isDark ? Colors.grey : Colors.black54;
    final white70OrBlack54 = isDark ? Colors.white70 : Colors.black54;
    final white10OrBlack12 = isDark ? Colors.white10 : Colors.black12;
    final white24OrBlack26 = isDark ? Colors.white24 : Colors.black26;

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: scaffoldBg,
            leading: CircleAvatar(
              backgroundColor: Colors.black45,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: widget.venue.gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      bottom: 20,
                      left: 20,
                      right: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.tealAccent.withAlpha(50),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: widget.venue.sports.map((sport) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 4.0),
                                  child: Text(
                                    '${_getSportEmoji(sport)} $sport',
                                    style: const TextStyle(
                                      color: Colors.tealAccent,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 10,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.venue.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Address & Rating Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: isDark ? null : [
                        BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 8, offset: const Offset(0, 2))
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.pin_drop_outlined, color: isDark ? Colors.tealAccent : const Color(0xFF0D9488)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                widget.venue.address,
                                style: TextStyle(color: white70OrBlack54, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                        Divider(color: white10OrBlack12, height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 20),
                                const SizedBox(width: 4),
                                Text(
                                  '${widget.venue.rating} / 5.0',
                                  style: TextStyle(color: mainText, fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: (isDark ? Colors.tealAccent : const Color(0xFF0D9488)).withAlpha(25),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${widget.venue.distance} km Terdekat',
                                style: TextStyle(color: isDark ? Colors.tealAccent : const Color(0xFF0D9488), fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          (isDark ? Colors.teal : const Color(0xFF0D9488)).withAlpha(40),
                          (isDark ? Colors.teal : const Color(0xFF0D9488)).withAlpha(10),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: (isDark ? Colors.tealAccent : const Color(0xFF0D9488)).withAlpha(30)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.sports_soccer_outlined, color: isDark ? Colors.tealAccent : const Color(0xFF0D9488), size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Rekomendasi untuk $_userName',
                                style: TextStyle(
                                  color: mainText,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.venue.sports.contains(_favSport)
                                    ? 'Sesuai dengan olahraga favorit Anda: $_favSport'
                                    : 'Cobalah cabang olahraga baru hari ini!',
                                style: TextStyle(
                                  color: subText,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Sport Selector (If venue offers multiple sports, e.g., Epicentrum has Padel & Tennis)
                  if (widget.venue.sports.length > 1) ...[
                    Text(
                      'Pilih Cabang Olahraga',
                      style: TextStyle(color: mainText, fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: widget.venue.sports.map((sport) {
                        final isSelected = _selectedSport == sport;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(
                              '${_getSportEmoji(sport)} $sport',
                              style: TextStyle(
                                color: isSelected 
                                    ? (isDark ? const Color(0xFF0F0F1E) : Colors.white) 
                                    : (isDark ? Colors.white : Colors.black87),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            selected: isSelected,
                            selectedColor: isDark ? Colors.tealAccent : const Color(0xFF0D9488),
                            backgroundColor: cardBg,
                            side: isDark ? BorderSide.none : BorderSide(color: Colors.black.withAlpha(15)),
                            onSelected: (selected) {
                              if (selected) {
                                setState(() {
                                  _selectedSport = sport;
                                });
                              }
                            },
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Facilities Section
                  Text(
                    'Fasilitas Lapangan',
                    style: TextStyle(color: mainText, fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.venue.facilities.map((fac) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: white10OrBlack12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(_getFacilityIcon(fac), size: 16, color: isDark ? Colors.tealAccent : const Color(0xFF0D9488)),
                            const SizedBox(width: 6),
                            Text(
                              fac,
                              style: TextStyle(color: white70OrBlack54, fontSize: 12),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Calendar Date Selector
                  Text(
                    'Pilih Tanggal Booking',
                    style: TextStyle(color: mainText, fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TableCalendar(
                    firstDay: DateTime.now(),
                    lastDay: DateTime.now().add(const Duration(days: 30)),
                    focusedDay: _selectedDate,
                    currentDay: DateTime.now(),
                    calendarFormat: CalendarFormat.week,
                    selectedDayPredicate: (day) {
                      return isSameDay(_selectedDate, day);
                    },
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _selectedDate = selectedDay;
                        _selectedTime = null; // Reset selected time when date changes
                        _generateMockBookings();
                      });
                    },
                    headerStyle: HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true,
                      titleTextStyle: TextStyle(color: mainText, fontWeight: FontWeight.bold, fontSize: 14),
                      leftChevronIcon: Icon(Icons.chevron_left, color: isDark ? Colors.tealAccent : const Color(0xFF0D9488), size: 20),
                      rightChevronIcon: Icon(Icons.chevron_right, color: isDark ? Colors.tealAccent : const Color(0xFF0D9488), size: 20),
                    ),
                    calendarStyle: CalendarStyle(
                      defaultTextStyle: TextStyle(color: mainText, fontSize: 13),
                      weekendTextStyle: TextStyle(color: subText, fontSize: 13),
                      selectedDecoration: BoxDecoration(
                        color: isDark ? Colors.tealAccent : const Color(0xFF0D9488),
                        shape: BoxShape.circle,
                      ),
                      selectedTextStyle: TextStyle(color: isDark ? const Color(0xFF0F0F1E) : Colors.white, fontWeight: FontWeight.bold),
                      todayDecoration: BoxDecoration(
                        color: (isDark ? Colors.tealAccent : const Color(0xFF0D9488)).withAlpha(50),
                        shape: BoxShape.circle,
                      ),
                      todayTextStyle: TextStyle(color: isDark ? Colors.tealAccent : const Color(0xFF0D9488)),
                    ),
                    daysOfWeekStyle: DaysOfWeekStyle(
                      weekdayStyle: TextStyle(color: subText, fontSize: 11),
                      weekendStyle: TextStyle(color: subText, fontSize: 11),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Court Visual Selector Map (CustomPainter)
                  CourtLayoutSelector(
                    totalCourts: 3,
                    selectedCourt: _selectedCourt,
                    onCourtSelected: (courtNum) {
                      setState(() {
                        _selectedCourt = courtNum;
                      });
                    },
                  ),
                  const SizedBox(height: 24),

                  // Time Slots Section
                  Text(
                    'Pilih Jadwal Main (Sesi 2 Jam)',
                    style: TextStyle(color: mainText, fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 2.8,
                    ),
                    itemCount: _timeSlots.length,
                    itemBuilder: (context, index) {
                      final slot = _timeSlots[index];
                      final isBooked = _mockBookedSlots.contains(slot);
                      final isSelected = _selectedTime == slot;

                      return GestureDetector(
                        onTap: isBooked
                            ? null
                            : () {
                                setState(() {
                                  _selectedTime = slot;
                                });
                              },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isBooked
                                ? (isDark ? const Color(0xFF161622) : Colors.grey.shade300)
                                : isSelected
                                    ? (isDark ? Colors.tealAccent.withAlpha(38) : const Color(0xFF0D9488).withAlpha(38))
                                    : cardBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isBooked
                                  ? Colors.transparent
                                  : isSelected
                                      ? (isDark ? Colors.tealAccent : const Color(0xFF0D9488))
                                      : white10OrBlack12,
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
                                        ? white24OrBlack26
                                        : isSelected
                                            ? (isDark ? Colors.tealAccent : const Color(0xFF0D9488))
                                            : mainText,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                if (isBooked) ...[
                                  const SizedBox(height: 2),
                                  const Text(
                                    'Penuh (Booked)',
                                    style: TextStyle(color: Colors.redAccent, fontSize: 9, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 100), // Spacing for floating bottom bar
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: cardBg,
          border: Border(top: BorderSide(color: white10OrBlack12)),
          boxShadow: isDark ? null : [
            BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 8, offset: const Offset(0, -2))
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tarif Lapangan',
                  style: TextStyle(color: subText, fontSize: 11),
                ),
                Text(
                  '${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(widget.venue.pricePerHour * 2)} / 2 Jam',
                  style: TextStyle(color: mainText, fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 16.0),
                child: SlideToConfirm(
                  text: 'Slide untuk Memesan',
                  onConfirm: _bookCourt,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
