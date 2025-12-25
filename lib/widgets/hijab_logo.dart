import 'package:flutter/material.dart';

class HijabLogo extends StatelessWidget {
  final double size;
  final Color? color;

  const HijabLogo({
    super.key,
    this.size = 60,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final logoColor = color ?? Theme.of(context).primaryColor;

    return CustomPaint(
      size: Size(size, size),
      painter: HijabLogoPainter(color: logoColor),
    );
  }
}

class HijabLogoPainter extends CustomPainter {
  final Color color;

  HijabLogoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);

    // Gambar siluet hijab yang mengalir (seperti pada gambar)
    final hijabPath = Path();

    // Mulai dari sisi kiri atas
    hijabPath.moveTo(size.width * 0.35, size.height * 0.15);

    // Kurva atas (bagian kepala)
    hijabPath.quadraticBezierTo(
      size.width * 0.42,
      size.height * 0.05,
      size.width * 0.50,
      size.height * 0.08,
    );

    hijabPath.quadraticBezierTo(
      size.width * 0.58,
      size.height * 0.05,
      size.width * 0.65,
      size.height * 0.15,
    );

    // Sisi kanan - hijab mengalir ke bawah
    hijabPath.quadraticBezierTo(
      size.width * 0.70,
      size.height * 0.30,
      size.width * 0.68,
      size.height * 0.50,
    );

    // Bagian bawah kanan dengan gelombang
    hijabPath.quadraticBezierTo(
      size.width * 0.66,
      size.height * 0.65,
      size.width * 0.62,
      size.height * 0.75,
    );

    // Lipatan bawah kanan
    hijabPath.quadraticBezierTo(
      size.width * 0.58,
      size.height * 0.82,
      size.width * 0.52,
      size.height * 0.85,
    );

    // Bagian bawah tengah
    hijabPath.quadraticBezierTo(
      size.width * 0.50,
      size.height * 0.88,
      size.width * 0.48,
      size.height * 0.85,
    );

    // Lipatan bawah kiri
    hijabPath.quadraticBezierTo(
      size.width * 0.42,
      size.height * 0.82,
      size.width * 0.38,
      size.height * 0.75,
    );

    // Bagian bawah kiri dengan gelombang
    hijabPath.quadraticBezierTo(
      size.width * 0.34,
      size.height * 0.65,
      size.width * 0.32,
      size.height * 0.50,
    );

    // Sisi kiri - hijab mengalir ke atas
    hijabPath.quadraticBezierTo(
      size.width * 0.30,
      size.height * 0.30,
      size.width * 0.35,
      size.height * 0.15,
    );

    hijabPath.close();

    // Gambar hijab
    canvas.drawPath(hijabPath, paint);

    // Gambar detail lipatan hijab (garis-garis halus)
    final detailPaint = Paint()
      ..color = color.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.01;

    // Lipatan kiri
    final fold1 = Path();
    fold1.moveTo(size.width * 0.38, size.height * 0.25);
    fold1.quadraticBezierTo(
      size.width * 0.36,
      size.height * 0.45,
      size.width * 0.40,
      size.height * 0.70,
    );
    canvas.drawPath(fold1, detailPaint);

    // Lipatan tengah
    final fold2 = Path();
    fold2.moveTo(size.width * 0.50, size.height * 0.12);
    fold2.quadraticBezierTo(
      size.width * 0.48,
      size.height * 0.50,
      size.width * 0.50,
      size.height * 0.83,
    );
    canvas.drawPath(fold2, detailPaint);

    // Lipatan kanan
    final fold3 = Path();
    fold3.moveTo(size.width * 0.62, size.height * 0.25);
    fold3.quadraticBezierTo(
      size.width * 0.64,
      size.height * 0.45,
      size.width * 0.60,
      size.height * 0.70,
    );
    canvas.drawPath(fold3, detailPaint);

    // Tambahan detail: garis kontur luar untuk emphasis
    final outlinePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.015;

    canvas.drawPath(hijabPath, outlinePaint);
  }

  @override
  bool shouldRepaint(HijabLogoPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}