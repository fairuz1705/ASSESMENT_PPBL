import 'package:flutter/material.dart';

class SlideToConfirm extends StatefulWidget {
  final String text;
  final VoidCallback onConfirm;
  final Color? backgroundColor;
  final Color? sliderColor;

  const SlideToConfirm({
    super.key,
    required this.text,
    required this.onConfirm,
    this.backgroundColor,
    this.sliderColor,
  });

  @override
  State<SlideToConfirm> createState() => _SlideToConfirmState();
}

class _SlideToConfirmState extends State<SlideToConfirm> {
  double _position = 0.0;
  bool _isFinished = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resolvedBg = widget.backgroundColor ?? (isDark ? const Color(0xFF0F0F1E) : Colors.grey.shade200);
    final resolvedSlider = widget.sliderColor ?? (isDark ? Colors.tealAccent : const Color(0xFF0D9488));
    final resolvedTextColor = isDark ? Colors.white70 : Colors.black54;
    final resolvedSuccessColor = isDark ? Colors.tealAccent : const Color(0xFF0D9488);
    final resolvedIconColor = isDark ? const Color(0xFF0F0F1E) : Colors.white;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxPosition = constraints.maxWidth - 52; // Width of circular slider is 48 + 4 margin

        return Container(
          height: 52,
          width: double.infinity,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: resolvedBg,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: isDark ? Colors.white.withAlpha(10) : Colors.black.withAlpha(15)),
          ),
          child: Stack(
            children: [
              // Sliding track guide text
              Center(
                child: Text(
                  _isFinished ? 'Booking Diproses...' : widget.text,
                  style: TextStyle(
                    color: _isFinished ? resolvedSuccessColor : resolvedTextColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              
              // Slide circular handler
              Positioned(
                left: _position,
                child: GestureDetector(
                  onHorizontalDragUpdate: (details) {
                    if (_isFinished) return;
                    setState(() {
                      _position += details.primaryDelta!;
                      if (_position < 0.0) _position = 0.0;
                      if (_position > maxPosition) _position = maxPosition;
                    });
                  },
                  onHorizontalDragEnd: (details) {
                    if (_isFinished) return;
                    if (_position >= maxPosition * 0.85) {
                      // Lock at end
                      setState(() {
                        _position = maxPosition;
                        _isFinished = true;
                      });
                      widget.onConfirm();
                      // Auto reset after success
                      Future.delayed(const Duration(milliseconds: 2000), () {
                        if (mounted) {
                          setState(() {
                            _position = 0.0;
                            _isFinished = false;
                          });
                        }
                      });
                    } else {
                      // Spring back to start
                      setState(() {
                        _position = 0.0;
                      });
                    }
                  },
                  child: Container(
                    width: 48,
                    height: 46,
                    decoration: BoxDecoration(
                      color: resolvedSlider,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: resolvedSlider.withAlpha(80),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        )
                      ]
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: resolvedIconColor,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
