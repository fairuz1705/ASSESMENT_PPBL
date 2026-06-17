import 'dart:math';
import 'package:flutter/material.dart';

class IntensityDial extends StatefulWidget {
  final double initialValue;
  final ValueChanged<double> onChanged;

  const IntensityDial({
    super.key,
    required this.initialValue,
    required this.onChanged,
  });

  @override
  State<IntensityDial> createState() => _IntensityDialState();
}

class _IntensityDialState extends State<IntensityDial> {
  late double _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
  }

  void _updateValue(Offset localPosition, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final x = localPosition.dx - centerX;
    final y = localPosition.dy - centerY;
    
    // Calculate angle in radians from -pi to pi
    double angle = atan2(y, x);
    
    // Convert angle to a value between 0.0 and 1.0
    // Shift angle so that 0 is at -pi/2 (top)
    double normalizedAngle = angle + pi / 2;
    if (normalizedAngle < 0) {
      normalizedAngle += 2 * pi;
    }
    
    // Convert 0 to 2*pi range to 1.0 to 10.0
    double pct = normalizedAngle / (2 * pi);
    double newValue = 1.0 + (pct * 9.0);
    newValue = newValue.clamp(1.0, 10.0);
    
    setState(() {
      _value = newValue;
    });
    widget.onChanged(newValue);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final valueColor = isDark ? Colors.white : Colors.black87;
    final labelColor = isDark ? Colors.grey : Colors.black54;

    final size = const Size(140, 140);
    return GestureDetector(
      onPanStart: (details) => _updateValue(details.localPosition, size),
      onPanUpdate: (details) => _updateValue(details.localPosition, size),
      child: SizedBox(
        width: size.width,
        height: size.height,
        child: CustomPaint(
          painter: _DialPainter(value: _value, isDark: isDark),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _value.toStringAsFixed(1),
                  style: TextStyle(
                    color: valueColor,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Intensitas',
                  style: TextStyle(
                    color: labelColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _getIntensityLabel(_value),
                  style: TextStyle(
                    color: _getIntensityColor(_value, isDark),
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getIntensityLabel(double val) {
    if (val < 4.0) return 'Ringan';
    if (val < 7.0) return 'Sedang';
    if (val < 9.0) return 'Berat';
    return 'Maksimal';
  }

  Color _getIntensityColor(double val, bool isDark) {
    if (val < 4.0) return Colors.greenAccent;
    if (val < 7.0) return isDark ? Colors.tealAccent : const Color(0xFF0D9488);
    if (val < 9.0) return Colors.orangeAccent;
    return Colors.redAccent;
  }
}

class _DialPainter extends CustomPainter {
  final double value;
  final bool isDark;

  _DialPainter({required this.value, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2, size.height / 2) - 8;
    
    // Draw background circle
    final bgPaint = Paint()
      ..color = isDark ? Colors.white.withAlpha(15) : Colors.black.withAlpha(15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;
    canvas.drawCircle(center, radius, bgPaint);

    // Draw active arc based on value (1.0 to 10.0)
    double pct = (value - 1.0) / 9.0;
    double sweepAngle = pct * 2 * pi;

    final activePaint = Paint()
      ..shader = SweepGradient(
        colors: [
          isDark ? Colors.tealAccent : const Color(0xFF0D9488), 
          Colors.purpleAccent, 
          Colors.redAccent
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 10;

    // Rotate sweep gradient so it starts at -pi/2 (top)
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-pi / 2);
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(0, 0), radius: radius),
      0,
      sweepAngle == 0 ? 0.001 : sweepAngle, // draw minimal arc if 0
      false,
      activePaint,
    );
    
    // Draw knob at the end of the arc
    final knobPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    final knobBorderPaint = Paint()
      ..color = isDark ? Colors.tealAccent : const Color(0xFF0D9488)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    double knobX = radius * cos(sweepAngle);
    double knobY = radius * sin(sweepAngle);
    
    canvas.drawCircle(Offset(knobX, knobY), 8, knobPaint);
    canvas.drawCircle(Offset(knobX, knobY), 8, knobBorderPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DialPainter oldDelegate) {
    return oldDelegate.value != value || oldDelegate.isDark != isDark;
  }
}
