import 'dart:math';
import 'package:flutter/material.dart';

enum CourtSurface { grass, hard, clay }

class CourtLayoutSelector extends StatefulWidget {
  final int totalCourts;
  final int selectedCourt;
  final Function(int) onCourtSelected;

  const CourtLayoutSelector({
    super.key,
    required this.totalCourts,
    required this.selectedCourt,
    required this.onCourtSelected,
  });

  @override
  State<CourtLayoutSelector> createState() => _CourtLayoutSelectorState();
}

class _CourtLayoutSelectorState extends State<CourtLayoutSelector> {
  CourtSurface _surface = CourtSurface.hard;
  double _scale = 1.0;
  double _previousScale = 1.0;

  void _cycleSurface() {
    setState(() {
      switch (_surface) {
        case CourtSurface.hard:
          _surface = CourtSurface.grass;
          break;
        case CourtSurface.grass:
          _surface = CourtSurface.clay;
          break;
        case CourtSurface.clay:
          _surface = CourtSurface.hard;
          break;
      }
    });
  }

  String _getSurfaceName() {
    switch (_surface) {
      case CourtSurface.hard:
        return 'Hard Court (Blue)';
      case CourtSurface.grass:
        return 'Grass Court (Green)';
      case CourtSurface.clay:
        return 'Clay Court (Terracotta)';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Pilih Lapangan (Visual Map)',
              style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
            ),
            GestureDetector(
              onTap: _cycleSurface,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.tealAccent.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.tealAccent.withAlpha(50)),
                ),
                child: Text(
                  _getSurfaceName(),
                  style: const TextStyle(color: Colors.tealAccent, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                '*Double-tap untuk permukaan. Pinch untuk Zoom. Tap untuk pilih.',
                style: TextStyle(color: Colors.grey, fontSize: 11, fontStyle: FontStyle.italic),
              ),
            ),
            if (_scale != 1.0)
              Text(
                'Zoom: ${_scale.toStringAsFixed(1)}x',
                style: const TextStyle(color: Colors.tealAccent, fontSize: 11, fontWeight: FontWeight.bold),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // Court CustomPainter wrapped in Gestures
        GestureDetector(
          onDoubleTap: _cycleSurface,
          onScaleStart: (details) {
            _previousScale = _scale;
          },
          onScaleUpdate: (details) {
            setState(() {
              _scale = (_previousScale * details.scale).clamp(0.8, 2.5);
            });
          },
          onTapUp: (details) {
            // Determine which court was tapped based on touch coordinates
            final renderBox = context.findRenderObject() as RenderBox?;
            if (renderBox == null) return;

            final localPos = details.localPosition;
            final width = renderBox.size.width;
            
            // Adjust localPos.dx for scale relative to center
            final centerX = width / 2;
            final adjustedX = centerX + (localPos.dx - centerX) / _scale;

            // We split the width by totalCourts to find which section was tapped
            final sectionWidth = width / widget.totalCourts;
            int tappedCourt = (adjustedX / sectionWidth).floor() + 1;
            
            // Clamp value
            if (tappedCourt < 1) tappedCourt = 1;
            if (tappedCourt > widget.totalCourts) tappedCourt = widget.totalCourts;

            widget.onCourtSelected(tappedCourt);
          },
          child: Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(30),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CustomPaint(
                painter: CourtPainter(
                  totalCourts: widget.totalCourts,
                  selectedCourt: widget.selectedCourt,
                  surface: _surface,
                  scale: _scale,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class CourtPainter extends CustomPainter {
  final int totalCourts;
  final int selectedCourt;
  final CourtSurface surface;
  final double scale;

  CourtPainter({
    required this.totalCourts,
    required this.selectedCourt,
    required this.surface,
    required this.scale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    canvas.translate(-size.width / 2, -size.height / 2);
    // 1. Get colors based on surface type
    Color courtColor;
    Color borderColor;
    Color lineColor = Colors.white.withAlpha(220);

    switch (surface) {
      case CourtSurface.hard:
        courtColor = const Color(0xFF0F52BA); // Sapphire Blue
        borderColor = const Color(0xFF0D9488); // Teal border
        break;
      case CourtSurface.grass:
        courtColor = const Color(0xFF1B4D3E); // Brunswick Green
        borderColor = const Color(0xFF2E8B57); // Sea Green border
        break;
      case CourtSurface.clay:
        courtColor = const Color(0xFFC2613D); // Terracotta Orange/Red
        borderColor = const Color(0xFF8B4513); // Brown border
        break;
    }

    final paintBgBorder = Paint()
      ..color = borderColor
      ..style = PaintingStyle.fill;

    final paintBgCourt = Paint()
      ..color = courtColor
      ..style = PaintingStyle.fill;

    final paintLine = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final paintNet = Paint()
      ..color = Colors.white54
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;

    // Draw overall boundary/background border
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paintBgBorder);

    // Calculate sub-court sizes
    final courtPaddingY = 16.0;
    final courtPaddingX = 16.0;
    final totalWidth = size.width - (courtPaddingX * 2);
    final courtHeight = size.height - (courtPaddingY * 2);
    final singleCourtWidth = totalWidth / totalCourts;

    // Loop to draw each court
    for (int i = 0; i < totalCourts; i++) {
      final courtLeft = courtPaddingX + (i * singleCourtWidth);
      final courtRight = courtLeft + singleCourtWidth;
      final courtTop = courtPaddingY;
      final courtBottom = size.height - courtPaddingY;

      final courtRect = Rect.fromLTRB(courtLeft + 6, courtTop, courtRight - 6, courtBottom);

      // Highlight selected court
      if (i + 1 == selectedCourt) {
        final highlightPaint = Paint()
          ..color = Colors.tealAccent.withAlpha(35)
          ..style = PaintingStyle.fill;
        canvas.drawRect(courtRect, highlightPaint);
      } else {
        canvas.drawRect(courtRect, paintBgCourt);
      }

      // Draw Court Boundary Line
      canvas.drawRect(courtRect, paintLine);

      // Draw Net (horizontal center line)
      final centerY = size.height / 2;
      canvas.drawLine(
        Offset(courtLeft + 6, centerY),
        Offset(courtRight - 6, centerY),
        paintNet,
      );

      // Draw service lines (tennis/padel styling)
      final serviceLineDist = courtHeight * 0.25;
      // Top service line
      canvas.drawLine(
        Offset(courtLeft + 6, centerY - serviceLineDist),
        Offset(courtRight - 6, centerY - serviceLineDist),
        paintLine,
      );
      // Bottom service line
      canvas.drawLine(
        Offset(courtLeft + 6, centerY + serviceLineDist),
        Offset(courtRight - 6, centerY + serviceLineDist),
        paintLine,
      );
      // Center service line (vertical split between service lines)
      canvas.drawLine(
        Offset(courtLeft + (singleCourtWidth / 2), centerY - serviceLineDist),
        Offset(courtLeft + (singleCourtWidth / 2), centerY + serviceLineDist),
        paintLine,
      );

      // Draw Court Labels
      final textPainter = TextPainter(
        textDirection: TextDirection.ltr,
      );

      textPainter.text = TextSpan(
        text: 'LAPANGAN ${i + 1}',
        style: TextStyle(
          color: (i + 1 == selectedCourt) ? Colors.tealAccent : Colors.white70,
          fontWeight: FontWeight.bold,
          fontSize: 10,
          letterSpacing: 0.5,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          courtLeft + (singleCourtWidth / 2) - (textPainter.width / 2),
          courtBottom - 25,
        ),
      );

      // If selected, draw a tiny yellow tennis ball marker on the court
      if (i + 1 == selectedCourt) {
        final ballPaint = Paint()
          ..color = const Color(0xFFCCFF00) // Neon tennis ball yellow
          ..style = PaintingStyle.fill;

        final ballOutline = Paint()
          ..color = Colors.black87
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;

        final ballCenter = Offset(courtLeft + (singleCourtWidth / 2), centerY + 20);
        canvas.drawCircle(ballCenter, 8.0, ballPaint);
        canvas.drawCircle(ballCenter, 8.0, ballOutline);

        // draw tennis ball seams
        canvas.drawArc(
          Rect.fromCircle(center: Offset(ballCenter.dx - 6, ballCenter.dy), radius: 6),
          -pi / 4,
          pi / 2,
          false,
          ballOutline,
        );
        canvas.drawArc(
          Rect.fromCircle(center: Offset(ballCenter.dx + 6, ballCenter.dy), radius: 6),
          3 * pi / 4,
          pi / 2,
          false,
          ballOutline,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CourtPainter oldDelegate) {
    return oldDelegate.totalCourts != totalCourts ||
        oldDelegate.selectedCourt != selectedCourt ||
        oldDelegate.surface != surface ||
        oldDelegate.scale != scale;
  }
}
