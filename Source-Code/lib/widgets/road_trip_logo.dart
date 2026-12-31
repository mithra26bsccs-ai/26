import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class RoadTripPalsLogo extends StatelessWidget {
  final double size;

  const RoadTripPalsLogo({super.key, this.size = 120});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: const LinearGradient(
          colors: [
            AppTheme.primaryTeal,
            Color(0xFF1A6B7C),
            AppTheme.sunsetOrange,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryTeal.withValues(alpha: 0.35),
            blurRadius: size * 0.24,
            offset: Offset(0, size * 0.10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.28),
        child: CustomPaint(
          painter: _LogoPainter(),
          child: Center(
            child: Padding(
              padding: EdgeInsets.only(top: size * 0.12),
              child: Icon(
                Icons.directions_car_filled_rounded,
                color: Colors.white,
                size: size * 0.44,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Glowing sun in upper-right
    final sunPaint = Paint()
      ..color = AppTheme.warmAmber.withValues(alpha: 0.90)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(size.width * 0.76, size.height * 0.24),
      size.width * 0.11,
      sunPaint,
    );

    // Subtle mountain silhouette
    final mountainPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;
    final mountainPath = Path()
      ..moveTo(0, size.height * 0.65)
      ..lineTo(size.width * 0.28, size.height * 0.38)
      ..lineTo(size.width * 0.56, size.height * 0.62)
      ..lineTo(size.width * 0.80, size.height * 0.42)
      ..lineTo(size.width, size.height * 0.66)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(mountainPath, mountainPaint);

    // Winding road ribbon at the bottom
    final roadPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.08
      ..strokeCap = StrokeCap.round;
    final roadPath = Path()
      ..moveTo(size.width * 0.18, size.height * 0.96)
      ..quadraticBezierTo(
        size.width * 0.48,
        size.height * 0.72,
        size.width * 0.84,
        size.height * 0.88,
      );
    canvas.drawPath(roadPath, roadPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
