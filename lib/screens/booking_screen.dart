import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tubesppbl/helpers/preference_helper.dart';
import 'package:tubesppbl/helpers/venue_data.dart';
import 'package:tubesppbl/screens/venue_detail_screen.dart';

class BookingScreen extends StatefulWidget {
  final VoidCallback onBookingSuccess;
  const BookingScreen({super.key, required this.onBookingSuccess});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  String _userName = 'Pemain Baru';
  String _favSport = 'Padel';

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final name = await PreferenceHelper.getUserName();
    final sport = await PreferenceHelper.getFavoriteSport();
    if (mounted) {
      setState(() {
        _userName = name;
        _favSport = sport;
      });
    }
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

  void _showVenueQuickPreview(Venue venue) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E1E2E) : Colors.white;
    final mainText = isDark ? Colors.white : Colors.black87;
    final subText = isDark ? Colors.grey : Colors.black54;
    final white70OrBlack54 = isDark ? Colors.white70 : Colors.black54;
    final white10OrBlack12 = isDark ? Colors.white10 : Colors.black12;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: cardBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          contentPadding: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header Banner
              Container(
                height: 110,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: venue.gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      bottom: 12,
                      left: 16,
                      right: 16,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            venue.name,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            venue.address,
                            style: const TextStyle(color: Colors.white70, fontSize: 10),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              '${venue.rating} / 5.0',
                              style: TextStyle(color: mainText, fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ],
                        ),
                        Text(
                          '${venue.distance} km Terdekat',
                          style: TextStyle(color: isDark ? Colors.tealAccent : const Color(0xFF0D9488), fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ],
                    ),
                    Divider(color: white10OrBlack12, height: 20),
                    Text(
                      'Fasilitas Lapangan:',
                      style: TextStyle(color: white70OrBlack54, fontWeight: FontWeight.bold, fontSize: 11),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: venue.facilities.map((fac) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF2A2B3D) : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: isDark ? Colors.white.withAlpha(5) : Colors.black.withAlpha(5)),
                          ),
                          child: Text(
                            fac,
                            style: TextStyle(color: white70OrBlack54, fontSize: 9),
                          ),
                        );
                      }).toList(),
                    ),
                    Divider(color: white10OrBlack12, height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Tarif Mulai', style: TextStyle(color: subText, fontSize: 9)),
                            Text(
                              '${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(venue.pricePerHour)}/jam',
                              style: TextStyle(color: mainText, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ],
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0D9488),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => VenueDetailScreen(venue: venue)),
                            ).then((booked) {
                              if (booked == true) {
                                widget.onBookingSuccess();
                              }
                            });
                          },
                          child: const Text('Pesan Sekarang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                        ),
                      ],
                    )
                  ],
                ),
              )
            ],
          ),
        );
      },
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

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: Column(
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
                      Text(
                        'Sewa Lapangan • $_favSport',
                        style: TextStyle(
                          color: isDark ? Colors.tealAccent : const Color(0xFF0D9488),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Tempat Olahraga Terdekat',
                        style: TextStyle(color: mainText, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Halo,',
                        style: TextStyle(color: subText, fontSize: 11),
                      ),
                      Text(
                        _userName,
                        style: TextStyle(
                          color: mainText,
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
          
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: VenueData.venues.length,
              itemBuilder: (context, index) {
                final venue = VenueData.venues[index];
                
                return GestureDetector(
                  onTap: () async {
                    final booked = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => VenueDetailScreen(venue: venue)),
                    );
                    if (booked == true) {
                      widget.onBookingSuccess();
                    }
                  },
                  onLongPress: () {
                    Feedback.forLongPress(context);
                    _showVenueQuickPreview(venue);
                  },
                  child: Card(
                    color: cardBg,
                    margin: const EdgeInsets.only(bottom: 16),
                    clipBehavior: Clip.antiAlias,
                    elevation: isDark ? 0 : 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: isDark ? Colors.white.withAlpha(10) : Colors.black.withAlpha(15)),
                    ),
                    child: Column(
                      children: [
                        // Gradient Banner
                        Container(
                          height: 90,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: venue.gradientColors,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                bottom: 12,
                                left: 16,
                                child: Text(
                                  venue.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 12,
                                right: 16,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.teal.withAlpha(38),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${venue.distance} km',
                                    style: TextStyle(
                                      color: isDark ? Colors.tealAccent : const Color(0xFF0D9488),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        // Details
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.star, color: Colors.amber, size: 16),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${venue.rating} / 5.0',
                                        style: TextStyle(color: white70OrBlack54, fontSize: 12, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    'Mulai ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(venue.pricePerHour)}/jam',
                                    style: TextStyle(
                                      color: isDark ? Colors.tealAccent : const Color(0xFF0D9488),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                venue.address,
                                style: TextStyle(color: subText, fontSize: 11),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 12),
                              
                              // Sports Tags
                              Row(
                                children: venue.sports.map((sport) {
                                  return Container(
                                    margin: const EdgeInsets.only(right: 6),
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: isDark ? const Color(0xFF2A2B3D) : Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: white10OrBlack12),
                                    ),
                                    child: Text(
                                      '${_getSportEmoji(sport)} $sport',
                                      style: TextStyle(color: white70OrBlack54, fontSize: 10, fontWeight: FontWeight.bold),
                                    ),
                                  );
                                }).toList(),
                              ),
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
        ],
      ),
    );
  }
}
