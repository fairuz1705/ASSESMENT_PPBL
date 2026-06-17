import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:tubesppbl/helpers/database_helper.dart';
import 'package:tubesppbl/helpers/preference_helper.dart';
import 'package:tubesppbl/models/partner_model.dart';
import 'package:tubesppbl/widgets/swipe_match_finder.dart';

class MabarScreen extends StatefulWidget {
  final VoidCallback onProfilePressed;
  const MabarScreen({super.key, required this.onProfilePressed});

  @override
  State<MabarScreen> createState() => MabarScreenState();
}

class MabarScreenState extends State<MabarScreen> {
  String _userName = 'Pemain Baru';
  String _favoriteSport = 'Padel';

  List<PartnerRequest> _partnerRequests = [];
  Map<int, List<String>> _participantsMap = {}; // roomId -> participantNames
  
  bool _isLoading = true;
  bool _isSwiperMode = false;
  String _selectedSportFilter = 'Semua';
  String _searchQuery = '';
  bool _sortByDistance = true; // true = Terdekat, false = Terbaru

  final List<String> _sportsFilterList = ['Semua', 'Padel', 'Tennis', 'Futsal', 'Sepak Bola', 'Badminton', 'Basketball', 'Volleyball'];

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
    final partnerReqs = await DatabaseHelper.instance.getPartnerRequests();

    final Map<int, List<String>> participants = {};
    for (var req in partnerReqs) {
      if (req.id != null) {
        final list = await DatabaseHelper.instance.getParticipantsForRoom(req.id!);
        participants[req.id!] = list;
      }
    }

    if (!mounted) return;

    setState(() {
      _userName = userName;
      _favoriteSport = favSport;
      _partnerRequests = partnerReqs;
      _participantsMap = participants;
      _isLoading = false;
    });
  }

  Future<void> _joinMatchRoom(int roomId) async {
    await DatabaseHelper.instance.insertParticipant(roomId, _userName);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Berhasil bergabung dengan room mabar!'),
        backgroundColor: Colors.teal,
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
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;
    final cardBg = isDark ? const Color(0xFF1E1E2E) : Colors.white;
    final mainText = isDark ? Colors.white : Colors.black87;
    final subText = isDark ? Colors.grey : Colors.black54;
    final white70OrBlack87 = isDark ? Colors.white70 : Colors.black87;
    final white30OrBlack38 = isDark ? Colors.white30 : Colors.black38;
    final white10OrBlack12 = isDark ? Colors.white10 : Colors.black12;
    final emptyAvatarBg = isDark ? const Color(0xFF2A2B3D) : Colors.grey.shade300;

    // Filter partner requests
    List<PartnerRequest> filteredList = _partnerRequests.where((req) {
      final matchesSport = _selectedSportFilter == 'Semua' || 
          req.sportType.toLowerCase() == _selectedSportFilter.toLowerCase();
      final matchesSearch = req.venue.toLowerCase().contains(_searchQuery.toLowerCase()) || 
          req.creatorName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          req.sportType.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesSport && matchesSearch;
    }).toList();

    // Sort
    if (_sortByDistance) {
      filteredList.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    } else {
      filteredList.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
    }

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.tealAccent))
          : Column(
              children: [
                // Sleek Header
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Discovery Feed', style: TextStyle(color: subText, fontSize: 12)),
                          Text(
                            'Mabar Terdekat $_favoriteSport',
                            style: TextStyle(color: mainText, fontSize: 20, fontWeight: FontWeight.bold),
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

                // Segmented Toggle View (List vs Swiper)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: isDark ? null : [
                        BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 4, offset: const Offset(0, 2))
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _isSwiperMode = false;
                              });
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: !_isSwiperMode
                                    ? const Color(0xFF0D9488)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.format_list_bulleted,
                                    size: 18,
                                    color: !_isSwiperMode ? Colors.white : subText,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Daftar Feed',
                                    style: TextStyle(
                                      color: !_isSwiperMode ? Colors.white : subText,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _isSwiperMode = true;
                              });
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: _isSwiperMode
                                    ? const Color(0xFF0D9488)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.style,
                                    size: 18,
                                    color: _isSwiperMode ? Colors.white : subText,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Match Finder',
                                    style: TextStyle(
                                      color: _isSwiperMode ? Colors.white : subText,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                if (!_isSwiperMode) ...[
                  // Search Bar & Sort Toggle
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 45,
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(10),
                              border: isDark ? null : Border.all(color: Colors.grey.shade300),
                            ),
                            child: TextField(
                              onChanged: (val) {
                                setState(() {
                                  _searchQuery = val;
                                });
                              },
                              style: TextStyle(color: mainText, fontSize: 14),
                              decoration: InputDecoration(
                                hintText: 'Cari tempat mabar atau pembuat...',
                                hintStyle: TextStyle(color: white30OrBlack38, fontSize: 13),
                                prefixIcon: Icon(Icons.search, color: subText, size: 20),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          height: 45,
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(10),
                            border: isDark ? null : Border.all(color: Colors.grey.shade300),
                          ),
                          child: IconButton(
                            tooltip: _sortByDistance ? 'Urutkan: Terdekat' : 'Urutkan: Terbaru',
                            icon: Icon(
                              _sortByDistance ? Icons.near_me : Icons.schedule,
                              color: const Color(0xFF0D9488),
                            ),
                            onPressed: () {
                              setState(() {
                                _sortByDistance = !_sortByDistance;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Categories Chips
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
                              sport == 'Semua' ? 'Semua' : '${_getSportEmoji(sport)} $sport',
                              style: TextStyle(
                                color: isSelected
                                    ? (isDark ? const Color(0xFF0F0F1E) : Colors.white)
                                    : mainText,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            selected: isSelected,
                            selectedColor: const Color(0xFF0D9488),
                            backgroundColor: cardBg,
                            checkmarkColor: Colors.transparent,
                            side: isSelected ? BorderSide.none : BorderSide(color: isDark ? Colors.transparent : Colors.grey.shade300),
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

                  // Rooms list
                  Expanded(
                    child: filteredList.isEmpty
                        ? _buildEmptyState(
                            Icons.sports_basketball_outlined,
                            'Tidak ada room mabar ditemukan.',
                            'Cobalah mengubah filter atau cari tempat mabar lain. Atau buat room baru!',
                          )
                        : RefreshIndicator(
                            color: const Color(0xFF0D9488),
                            backgroundColor: cardBg,
                            onRefresh: loadAllData,
                            child: ListView.builder(
                              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 80),
                              itemCount: filteredList.length,
                              itemBuilder: (context, index) {
                                final req = filteredList[index];
                                final participants = _participantsMap[req.id] ?? [];
                                final isJoined = participants.contains(_userName);
                                final isCreator = req.creatorName == _userName;
                                final slotsFilled = participants.length;
                                final slotsLeft = req.slotsNeeded - slotsFilled;
                                final isFull = slotsLeft <= 0;

                                return Card(
                                  color: cardBg,
                                  margin: const EdgeInsets.only(bottom: 12),
                                  elevation: isDark ? 0 : 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    side: isJoined
                                        ? const BorderSide(color: Colors.teal, width: 1.5)
                                        : BorderSide(color: isDark ? Colors.white.withAlpha(10) : Colors.black.withAlpha(15)),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Card Header
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.all(6),
                                                  decoration: BoxDecoration(
                                                    color: Colors.teal.withAlpha(38),
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  child: Text(
                                                    _getSportEmoji(req.sportType),
                                                    style: const TextStyle(fontSize: 16),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      req.creatorName,
                                                      style: TextStyle(color: mainText, fontWeight: FontWeight.bold, fontSize: 13),
                                                    ),
                                                    Text('Host Room', style: TextStyle(color: subText, fontSize: 10)),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            CircularPercentIndicator(
                                              radius: 18.0,
                                              lineWidth: 3.0,
                                              percent: (slotsFilled / req.slotsNeeded).clamp(0.0, 1.0),
                                              center: Text(
                                                isFull ? '0' : '$slotsLeft',
                                                style: TextStyle(
                                                  color: isFull ? Colors.redAccent : const Color(0xFF0D9488),
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 9,
                                                ),
                                              ),
                                              footer: Padding(
                                                padding: const EdgeInsets.only(top: 2.0),
                                                child: Text(
                                                  isFull ? 'Penuh' : 'Slot',
                                                  style: TextStyle(
                                                    color: isFull ? Colors.redAccent : subText,
                                                    fontSize: 7,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              circularStrokeCap: CircularStrokeCap.round,
                                              backgroundColor: isDark ? Colors.white10 : Colors.black12,
                                              progressColor: isFull ? Colors.redAccent : const Color(0xFF0D9488),
                                            ),
                                          ],
                                        ),
                                        Divider(color: white10OrBlack12, height: 24),
                                        
                                        // Match Venue and Distance
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Mabar ${req.sportType}',
                                                    style: TextStyle(color: mainText, fontWeight: FontWeight.bold, fontSize: 16),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Row(
                                                    children: [
                                                      Icon(Icons.pin_drop_outlined, size: 13, color: subText),
                                                      const SizedBox(width: 4),
                                                      Expanded(
                                                        child: Text(
                                                          req.venue,
                                                          style: TextStyle(color: subText, fontSize: 12),
                                                          overflow: TextOverflow.ellipsis,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: Colors.teal.withAlpha(25),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: const Text(
                                                'km',
                                                style: TextStyle(color: Color(0xFF0D9488), fontWeight: FontWeight.bold, fontSize: 11),
                                              ),
                                              // Wait, the label has km, let's keep req.distanceKm
                                            ),
                                            // Let's restore the distance label
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: Colors.teal.withAlpha(25),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                '${req.distanceKm} km',
                                                style: const TextStyle(color: Color(0xFF0D9488), fontWeight: FontWeight.bold, fontSize: 11),
                                              ),
                                            ),
                                          ].sublist(0, 2) + [ // prevent double distance container
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: Colors.teal.withAlpha(25),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                '${req.distanceKm} km',
                                                style: const TextStyle(color: Color(0xFF0D9488), fontWeight: FontWeight.bold, fontSize: 11),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),

                                        // Date & Time
                                        Row(
                                          children: [
                                            Icon(Icons.calendar_today, size: 12, color: subText),
                                            const SizedBox(width: 4),
                                            Text(req.matchDate, style: TextStyle(color: white70OrBlack87, fontSize: 12)),
                                            const SizedBox(width: 16),
                                            Icon(Icons.access_time, size: 12, color: subText),
                                            const SizedBox(width: 4),
                                            Text(req.matchTime, style: TextStyle(color: white70OrBlack87, fontSize: 12)),
                                          ],
                                        ),
                                        const SizedBox(height: 16),

                                        // Participant list stacked avatars
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text('Pemain Terdaftar', style: TextStyle(color: subText, fontSize: 10)),
                                                const SizedBox(height: 4),
                                                _buildAvatarPile(req.creatorName, participants, req.slotsNeeded),
                                              ],
                                            ),
                                            Row(
                                              children: [
                                                if (isCreator) ...[
                                                  IconButton(
                                                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
                                                    onPressed: () {
                                                      if (req.id != null) {
                                                        _deletePartnerRequest(req.id!);
                                                      }
                                                    },
                                                  ),
                                                ] else ...[
                                                  if (isJoined) ...[
                                                    ElevatedButton(
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor: Colors.transparent,
                                                        foregroundColor: Colors.redAccent,
                                                        shadowColor: Colors.transparent,
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius: BorderRadius.circular(8),
                                                          side: const BorderSide(color: Colors.redAccent, width: 1),
                                                        ),
                                                      ),
                                                      onPressed: () {
                                                        if (req.id != null) {
                                                          _leaveMatchRoom(req.id!);
                                                        }
                                                      },
                                                      child: const Text('Batal Gabung', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                                    ),
                                                  ] else ...[
                                                    ElevatedButton(
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor: isFull ? emptyAvatarBg : const Color(0xFF0D9488),
                                                        foregroundColor: isFull
                                                            ? (isDark ? Colors.white30 : Colors.black38)
                                                            : Colors.white,
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius: BorderRadius.circular(8),
                                                        ),
                                                      ),
                                                      onPressed: isFull
                                                          ? null
                                                          : () {
                                                              if (req.id != null) {
                                                                _joinMatchRoom(req.id!);
                                                              }
                                                            },
                                                      child: const Text('Gabung', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                                    ),
                                                  ],
                                                ],
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                ] else
                  Expanded(
                    child: SwipeMatchFinder(
                      matchRooms: filteredList,
                      participantsMap: _participantsMap,
                      currentUserName: _userName,
                      onSwipeRight: (room) {
                        if (room.id != null) {
                           _joinMatchRoom(room.id!);
                        }
                      },
                      onSwipeLeft: (room) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Melewati mabar di ${room.venue}'),
                            duration: const Duration(milliseconds: 800),
                            backgroundColor: cardBg,
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildAvatarPile(String creator, List<String> participants, int slotsNeeded) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final List<Widget> avatars = [];
    final double overlap = 10.0;
    
    // Creator avatar
    avatars.add(
      CircleAvatar(
        radius: 13,
        backgroundColor: const Color(0xFF0D9488),
        child: Text(
          creator.substring(0, creator.isNotEmpty ? 1 : 0).toUpperCase(),
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
    
    // Participant avatars
    for (var part in participants) {
      final isMe = part == _userName;
      avatars.add(
        CircleAvatar(
          radius: 13,
          backgroundColor: isMe ? Colors.teal : const Color(0xFF3B82F6),
          child: Text(
            isMe ? "Yo" : part.substring(0, part.isNotEmpty ? 1 : 0).toUpperCase(),
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
      );
    }
    
    // Empty slots representation
    final filledCount = participants.length;
    final remaining = slotsNeeded - filledCount;
    
    int maxRemainingRender = 3;
    for (int i = 0; i < (remaining > maxRemainingRender ? maxRemainingRender : remaining); i++) {
      avatars.add(
        CircleAvatar(
          radius: 13,
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: isDark ? Colors.white24 : Colors.black26),
            ),
            child: Center(
              child: Icon(Icons.add, size: 10, color: isDark ? Colors.white24 : Colors.black26),
            ),
          ),
        ),
      );
    }
    
    if (remaining > maxRemainingRender) {
      avatars.add(
        CircleAvatar(
          radius: 13,
          backgroundColor: isDark ? const Color(0xFF2A2B3D) : Colors.grey.shade300,
          child: Text(
            "+${remaining - maxRemainingRender}",
            style: TextStyle(fontSize: 8, color: isDark ? Colors.white70 : Colors.black54, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }
    
    return SizedBox(
      height: 26,
      width: 150,
      child: Stack(
        children: List.generate(avatars.length, (index) {
          return Positioned(
            left: index * (26 - overlap),
            child: avatars[index],
          );
        }),
      ),
    );
  }

  Widget _buildEmptyState(IconData icon, String title, String description) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: isDark ? Colors.white.withAlpha(25) : Colors.black.withAlpha(25),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(color: isDark ? Colors.white70 : Colors.black87, fontSize: 15, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: TextStyle(color: isDark ? Colors.grey : Colors.black54, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
