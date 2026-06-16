import 'package:flutter/material.dart';

class SlideToConfirm extends StatefulWidget {
  final String text;
  final VoidCallback onConfirm;
  final Color backgroundColor;
  final Color sliderColor;

  const SlideToConfirm({
    super.key,
    required this.text,
    required this.onConfirm,
    this.backgroundColor = const Color(0xFF0F0F1E),
    this.sliderColor = Colors.tealAccent,
  });

  @override
  State<SlideToConfirm> createState() => _SlideToConfirmState();
}

class _SlideToConfirmState extends State<SlideToConfirm> {
  double _position = 0.0;
  bool _isFinished = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxPosition = constraints.maxWidth - 52; // Width of circular slider is 48 + 4 margin

        return Container(
          height: 52,
          width: double.infinity,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: widget.backgroundColor,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.white.withAlpha(10)),
          ),
          child: Stack(
            children: [
              // Sliding track guide text
              Center(
                child: Text(
                  _isFinished ? 'Booking Diproses...' : widget.text,
                  style: TextStyle(
                    color: _isFinished ? Colors.tealAccent : Colors.white70,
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
                      color: widget.sliderColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: widget.sliderColor.withAlpha(80),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        )
                      ]
                    ),
                    child: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Color(0xFF0F0F1E),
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
