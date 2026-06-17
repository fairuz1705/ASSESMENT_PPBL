import 'dart:math';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:tubesppbl/models/partner_model.dart';

class SwipeMatchFinder extends StatefulWidget {
  final List<PartnerRequest> matchRooms;
  final Function(PartnerRequest) onSwipeRight; // Join
  final Function(PartnerRequest) onSwipeLeft;  // Skip
  final Map<int, List<String>> participantsMap;
  final String currentUserName;

  const SwipeMatchFinder({
    super.key,
    required this.matchRooms,
    required this.onSwipeRight,
    required this.onSwipeLeft,
    required this.participantsMap,
    required this.currentUserName,
  });

  @override
  State<SwipeMatchFinder> createState() => _SwipeMatchFinderState();
}

class _SwipeMatchFinderState extends State<SwipeMatchFinder> with SingleTickerProviderStateMixin {
  late AnimationController _swipeController;
  late Animation<Offset> _swipeAnimation;
  late Animation<double> _rotationAnimation;

  Offset _cardOffset = Offset.zero;
  bool _isDragging = false;
  int _cardIndex = 0;

  @override
  void initState() {
    super.initState();
    _swipeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _swipeAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: Offset.zero,
    ).animate(_swipeController);

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.0,
    ).animate(_swipeController);

    _swipeController.addListener(() {
      setState(() {
        _cardOffset = _swipeAnimation.value;
      });
    });

    _swipeController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Animation finished, trigger action and move to next card
        final rooms = _getActiveRooms();
        if (_cardIndex < rooms.length) {
          final swipedRoom = rooms[_cardIndex];
          if (_cardOffset.dx > 100) {
            widget.onSwipeRight(swipedRoom);
          } else if (_cardOffset.dx < -100) {
            widget.onSwipeLeft(swipedRoom);
          }
        }

        _swipeController.reset();
        setState(() {
          _cardOffset = Offset.zero;
          _cardIndex++;
        });
      }
    });
  }

  @override
  void dispose() {
    _swipeController.dispose();
    super.dispose();
  }

  // Filter out rooms that the user is already participant of
  List<PartnerRequest> _getActiveRooms() {
    return widget.matchRooms.where((room) {
      final participants = widget.participantsMap[room.id] ?? [];
      final isCreator = room.creatorName == widget.currentUserName;
      final isJoined = participants.contains(widget.currentUserName);
      // Don't show rooms user created or already joined
      return !isCreator && !isJoined;
    }).toList();
  }

  void _swipeRight() {
    final activeRooms = _getActiveRooms();
    if (_cardIndex >= activeRooms.length) return;

    _swipeAnimation = Tween<Offset>(
      begin: _cardOffset,
      end: const Offset(500.0, 50.0),
    ).animate(
      CurvedAnimation(parent: _swipeController, curve: Curves.easeOut),
    );
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.3,
    ).animate(
      CurvedAnimation(parent: _swipeController, curve: Curves.easeOut),
    );
    _swipeController.forward();
  }

  void _swipeLeft() {
    final activeRooms = _getActiveRooms();
    if (_cardIndex >= activeRooms.length) return;

    _swipeAnimation = Tween<Offset>(
      begin: _cardOffset,
      end: const Offset(-500.0, 50.0),
    ).animate(
      CurvedAnimation(parent: _swipeController, curve: Curves.easeOut),
    );
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: -0.3,
    ).animate(
      CurvedAnimation(parent: _swipeController, curve: Curves.easeOut),
    );
    _swipeController.forward();
  }

  void _resetPosition() {
    _swipeAnimation = Tween<Offset>(
      begin: _cardOffset,
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _swipeController, curve: Curves.elasticOut),
    );
    _rotationAnimation = Tween<double>(
      begin: _rotationAnimation.value,
      end: 0.0,
    ).animate(
      CurvedAnimation(parent: _swipeController, curve: Curves.elasticOut),
    );
    _swipeController.forward(from: 0.0);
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

  Widget _getSportIcon(String sport, {required double size, required Color color}) {
    switch (sport.toLowerCase()) {
      case 'padel':
      case 'tennis':
        return Icon(Icons.sports_tennis, size: size, color: color);
      case 'futsal':
      case 'sepak bola':
        return FaIcon(FontAwesomeIcons.futbol, size: size, color: color);
      case 'badminton':
        return Icon(Icons.sports_tennis, size: size, color: color); // FontAwesome lacks badminton, fallback
      case 'basketball':
        return FaIcon(FontAwesomeIcons.basketball, size: size, color: color);
      case 'volleyball':
        return FaIcon(FontAwesomeIcons.volleyball, size: size, color: color);
      default:
        return FaIcon(FontAwesomeIcons.personRunning, size: size, color: color);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E1E2E) : Colors.white;
    final mainText = isDark ? Colors.white : Colors.black87;
    final subText = isDark ? Colors.grey : Colors.black54;
    final accentTeal = isDark ? Colors.tealAccent : const Color(0xFF0D9488);

    final activeRooms = _getActiveRooms();

    if (_cardIndex >= activeRooms.length) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.teal.withAlpha(25),
                  border: Border.all(color: accentTeal.withAlpha(50), width: 1.5),
                ),
                child: FaIcon(
                  FontAwesomeIcons.trophy,
                  size: 64,
                  color: accentTeal,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Semua Sudah Terbaca!',
                style: TextStyle(color: mainText, fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Tidak ada room mabar baru di sekitar Anda saat ini. Silakan buat mabar baru Anda sendiri!',
                style: TextStyle(color: subText, fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentTeal,
                  foregroundColor: isDark ? const Color(0xFF0F0F1E) : Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                icon: const Icon(Icons.refresh),
                label: const Text('Ulangi Discovery', style: TextStyle(fontWeight: FontWeight.bold)),
                onPressed: () {
                  setState(() {
                    _cardIndex = 0;
                  });
                },
              )
            ],
          ),
        ),
      );
    }

    final currentRoom = activeRooms[_cardIndex];
    final nextRoomIndex = _cardIndex + 1;
    final hasNextRoom = nextRoomIndex < activeRooms.length;
    final nextRoom = hasNextRoom ? activeRooms[nextRoomIndex] : null;

    // Swipe progress indicator calculations
    double swipeProgress = (_cardOffset.dx / 150.0).clamp(-1.0, 1.0);

    return Column(
      children: [
        // Cards Stack
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Next Card (Background Card)
                if (nextRoom != null)
                  Positioned.fill(
                    child: Transform.scale(
                      scale: 0.95,
                      alignment: Alignment.bottomCenter,
                      child: Opacity(
                        opacity: 0.6,
                        child: _buildCardContent(nextRoom),
                      ),
                    ),
                  ),

                // Top Card (Interactive Card)
                Positioned.fill(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final cardWidth = constraints.maxWidth;
                      final rotationAngle = _isDragging 
                          ? (_cardOffset.dx / cardWidth) * (pi / 12)
                          : _rotationAnimation.value;

                      return GestureDetector(
                        onPanStart: (details) {
                          setState(() {
                            _isDragging = true;
                          });
                        },
                        onPanUpdate: (details) {
                          setState(() {
                            _cardOffset += details.delta;
                          });
                        },
                        onPanEnd: (details) {
                          setState(() {
                            _isDragging = false;
                          });

                          // Determine if swipe velocity or distance meets threshold
                          final velocity = details.velocity.pixelsPerSecond.dx;
                          if (_cardOffset.dx > 120 || velocity > 500) {
                            _swipeRight();
                          } else if (_cardOffset.dx < -120 || velocity < -500) {
                            _swipeLeft();
                          } else {
                            _resetPosition();
                          }
                        },
                        child: Transform.translate(
                          offset: _cardOffset,
                          child: Transform.rotate(
                            angle: rotationAngle,
                            child: Stack(
                              children: [
                                _buildCardContent(currentRoom),
                                // Overlay Badges
                                if (swipeProgress > 0)
                                  Positioned(
                                    top: 40,
                                    left: 40,
                                    child: Transform.rotate(
                                      angle: -0.2,
                                      child: Opacity(
                                        opacity: swipeProgress,
                                        child: _buildOverlayBadge('GABUNG', Colors.tealAccent),
                                      ),
                                    ),
                                  ),
                                if (swipeProgress < 0)
                                  Positioned(
                                    top: 40,
                                    right: 40,
                                    child: Transform.rotate(
                                      angle: 0.2,
                                      child: Opacity(
                                        opacity: -swipeProgress,
                                        child: _buildOverlayBadge('LEWATI', Colors.redAccent),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),

        // Controls Buttons (SKIP / JOIN)
        Padding(
          padding: const EdgeInsets.only(bottom: 24.0, left: 32, right: 32),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Skip Button
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: cardBg,
                  shadowColor: Colors.black45,
                  elevation: 6,
                  padding: const EdgeInsets.all(16),
                  side: BorderSide(color: Colors.redAccent.withAlpha(50), width: 1.5),
                ),
                icon: const Icon(Icons.close, color: Colors.redAccent, size: 28),
                onPressed: _swipeLeft,
              ),
              
              // Mabar Info
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.teal.withAlpha(20),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: accentTeal.withAlpha(30)),
                ),
                child: Text(
                  '${_cardIndex + 1} / ${activeRooms.length} Mabar',
                  style: TextStyle(color: accentTeal, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),

              // Join Button
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: cardBg,
                  shadowColor: Colors.black45,
                  elevation: 6,
                  padding: const EdgeInsets.all(16),
                  side: BorderSide(color: accentTeal.withAlpha(50), width: 1.5),
                ),
                icon: Icon(Icons.favorite, color: accentTeal, size: 28),
                onPressed: _swipeRight,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOverlayBadge(String text, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F0F1E) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: 3),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 28,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _buildCardContent(PartnerRequest room) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E1E2E) : Colors.white;
    final mainText = isDark ? Colors.white : Colors.black87;
    final subText = isDark ? Colors.grey : Colors.black54;
    final white70OrBlack87 = isDark ? Colors.white70 : Colors.black87;
    final white10OrBlack12 = isDark ? Colors.white10 : Colors.black12;
    final innerBg = isDark ? const Color(0xFF0F0F1E) : Colors.grey.shade100;
    final accentTeal = isDark ? Colors.tealAccent : const Color(0xFF0D9488);

    final participants = widget.participantsMap[room.id] ?? [];
    final slotsLeft = room.slotsNeeded - participants.length;

    return Card(
      color: cardBg,
      elevation: isDark ? 2 : 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: isDark ? Colors.white.withAlpha(8) : Colors.black.withAlpha(12), width: 1),
      ),
      child: Container(
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: [
              cardBg,
              isDark ? const Color(0xFF161622) : Colors.grey.shade100,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card Top (Sport Category & Distance Badge)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: (isDark ? Colors.teal : const Color(0xFF0D9488)).withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: accentTeal.withAlpha(40)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _getSportEmoji(room.sportType),
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        room.sportType,
                        style: TextStyle(color: accentTeal, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: accentTeal.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${room.distanceKm} km',
                    style: TextStyle(color: accentTeal, fontWeight: FontWeight.bold, fontSize: 11),
                  ),
                ),
              ],
            ),
            const Spacer(),

            // Sport Big Icon Visual
            Center(
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: innerBg,
                  boxShadow: [
                    BoxShadow(
                      color: accentTeal.withAlpha(15),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: _getSportIcon(
                  room.sportType,
                  size: 72,
                  color: accentTeal,
                ),
              ),
            ),
            const Spacer(),

            // Match Title & Venue
            Text(
              'Mabar ${room.sportType}',
              style: TextStyle(
                color: mainText,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.pin_drop_outlined, color: subText, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    room.venue,
                    style: TextStyle(color: subText, fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Date & Time Box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: innerBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: white10OrBlack12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today, color: accentTeal, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          room.matchDate,
                          style: TextStyle(color: white70OrBlack87, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Container(height: 20, width: 1, color: white10OrBlack12),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.access_time, color: accentTeal, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          room.matchTime,
                          style: TextStyle(color: white70OrBlack87, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Slot occupancy indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pembuat Mabar',
                      style: TextStyle(color: subText, fontSize: 11),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      room.creatorName,
                      style: TextStyle(color: mainText, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: slotsLeft <= 0 ? Colors.redAccent.withAlpha(20) : Colors.amber.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: slotsLeft <= 0 ? Colors.redAccent.withAlpha(40) : Colors.amber.withAlpha(40)),
                  ),
                  child: Text(
                    slotsLeft <= 0 ? 'Penuh' : 'Sisa $slotsLeft Slot',
                    style: TextStyle(
                      color: slotsLeft <= 0 ? Colors.redAccent : Colors.amber,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
