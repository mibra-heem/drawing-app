import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class RgbPlaneButton extends StatefulWidget {
  final VoidCallback onTap;
  const RgbPlaneButton({super.key, required this.onTap});

  @override
  State<RgbPlaneButton> createState() => _RgbPlaneButtonState();
}

class _RgbPlaneButtonState extends State<RgbPlaneButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    const double size = 30.0; // The desired size of the button

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      // onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: _isPressed
                ? CupertinoColors.black.withAlpha(100)
                : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: [
            // Standard shadow for depth
            BoxShadow(
              color: CupertinoColors.black.withOpacity(_isPressed ? 0.05 : 0.1),
              offset: const Offset(0, 4),
              blurRadius: _isPressed ? 4 : 8,
              spreadRadius: 1,
            ),
            // The magic "inner shadow" that makes it look polished
            if (!_isPressed)
              BoxShadow(
                color: CupertinoColors.white.withOpacity(0.5),
                offset: const Offset(0, -1), // Shifting up creates "lift"
                blurRadius: 3,
                spreadRadius: -2,
              ),
          ],
        ),
        child: ClipOval(child: CustomPaint(painter: RgbPlanePainter())),
      ),
    );
  }
}

class RgbPlanePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Define the color stops across the 360-degree circle
    final gradient = const SweepGradient(
      center: Alignment.center,
      startAngle: 0.0,
      endAngle: 2 * pi,
      colors: [
        CupertinoColors.systemRed, // 0 degrees
        CupertinoColors.systemYellow, // 60 degrees (Mixed Red+Green)
        CupertinoColors.systemGreen, // 120 degrees
        Colors.cyan, // 180 degrees (Mixed Green+Blue)
        CupertinoColors.systemBlue, // 240 degrees
        Colors.purpleAccent, // 300 degrees (Mixed Blue+Red)
        CupertinoColors.systemRed, // 360 degrees (Loop back)
      ],
      stops: [0.0, 0.166, 0.333, 0.5, 0.666, 0.833, 1.0],
    );

    final paint = Paint()
      ..shader = gradient
          .createShader(rect) // Use the gradient as the paint
      ..style = PaintingStyle.fill;

    // Optional: Add a subtle overlay to simulate lighting/glass effect
    final Paint overlayPaint = Paint()
      ..color = CupertinoColors.white.withOpacity(0.1)
      ..maskFilter = const MaskFilter.blur(BlurStyle.inner, 4);

    canvas.drawCircle(rect.center, size.width / 2, paint);

    // Draw the subtle highlight
    canvas.drawCircle(rect.center, (size.width / 2), overlayPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false; // The gradient doesn't change
  }
}
