import 'package:flutter/material.dart';

/// The LagosKonect brand mark — mirrors the web app's own logo
/// (assets/icons/logo-green.svg): a rounded green-gradient plate, a gold
/// corner accent, and a white "LK" wordmark.
///
/// Drawn in code instead of shipped as a raster asset so it's pixel-crisp at
/// any size and can never drift from the web app's actual mark again.
class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _AppLogoPainter(),
        child: Center(
          child: Text(
            'LK',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: size * 0.375,
              letterSpacing: -0.5,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _AppLogoPainter extends CustomPainter {
  static const _gradientStart = Color(0xFF0D4724);
  static const _gradientEnd = Color(0xFF068927);
  static const _gold = Color(0xFFE5B23A);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(size.width * 0.25));

    canvas.save();
    canvas.clipRRect(rrect);

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_gradientStart, _gradientEnd],
        ).createShader(rect),
    );

    // Gold corner wedge in the top-right, matching the SVG's
    // "M40 0 H30 A10 10 0 0 1 40 10 Z" on a 40x40 viewBox.
    final cornerRadius = size.width * 0.25;
    final goldPath = Path()
      ..moveTo(size.width - cornerRadius, 0)
      ..lineTo(size.width, 0)
      ..arcToPoint(
        Offset(size.width, cornerRadius),
        radius: Radius.circular(cornerRadius),
      )
      ..close();
    canvas.drawPath(goldPath, Paint()..color = _gold);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AppLogoPainter oldDelegate) => false;
}
