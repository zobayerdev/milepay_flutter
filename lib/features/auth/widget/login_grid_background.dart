import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';

class LoginGridBackground extends StatelessWidget {
  final Widget child;

  const LoginGridBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.cA7E3C9,
            AppColors.cD6F3E8,
            AppColors.cF9FAFB,
            AppColors.cDCE8FA,
          ],
          stops: [0.0, 0.28, 0.62, 1.0],
        ),
      ),
      child: CustomPaint(painter: _SubtleGridPainter(), child: child),
    );
  }
}

class _SubtleGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = AppColors.cFFFFFF.withValues(alpha: 0.45)
      ..strokeWidth = 1;

    final double step = 36.w;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    final dotPaint = Paint()..color = AppColors.c10B981.withValues(alpha: 0.35);
    canvas.drawCircle(
      Offset(size.width * 0.26, size.height * 0.14),
      5,
      dotPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.86),
      5,
      Paint()..color = AppColors.c1E90FF.withValues(alpha: 0.45),
    );
    canvas.drawCircle(
      Offset(size.width * 0.72, size.height * 0.18),
      3.5,
      Paint()..color = AppColors.c0F766E.withValues(alpha: 0.35),
    );

    final orbitPaint = Paint()
      ..color = AppColors.c0F172A.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.shortestSide * 0.48,
      orbitPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
