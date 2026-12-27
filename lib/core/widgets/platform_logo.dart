import 'package:material_ui/material_ui.dart';

/// Plateformes prises en charge par Ngenou.
enum PlatformBrand { android, windows, linux }

/// Logos vectoriels cohérents pour Android (robot), Windows (fenêtre 4 carreaux)
/// et Linux (pingouin Tux) partagés sur tout le site Ngenou Web.
class PlatformLogo extends StatelessWidget {
  final PlatformBrand platform;
  final Color color;
  final double size;

  const PlatformLogo({
    super.key,
    required this.platform,
    required this.color,
    this.size = 20,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: switch (platform) {
        PlatformBrand.android => _AndroidLogoPainter(color: color),
        PlatformBrand.windows => _WindowsLogoPainter(color: color),
        PlatformBrand.linux => _LinuxLogoPainter(color: color),
      },
    );
  }
}

/// Logo Android : robot simplifié.
class _AndroidLogoPainter extends CustomPainter {
  final Color color;
  const _AndroidLogoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    final bodyRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.14, h * 0.38, w * 0.72, h * 0.48),
      topLeft: const Radius.circular(2),
      topRight: const Radius.circular(2),
      bottomLeft: const Radius.circular(3),
      bottomRight: const Radius.circular(3),
    );
    canvas.drawRRect(bodyRect, paint);

    final headPath = Path()
      ..addArc(
        Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.36),
          width: w * 0.64,
          height: h * 0.46,
        ),
        3.14159,
        3.14159,
      )
      ..close();
    canvas.drawPath(headPath, paint);

    final eyePaint = Paint()..color = const Color(0xFF0A1428);
    canvas.drawCircle(Offset(w * 0.37, h * 0.28), w * 0.05, eyePaint);
    canvas.drawCircle(Offset(w * 0.63, h * 0.28), w * 0.05, eyePaint);

    final antennaPaint = Paint()
      ..color = color
      ..strokeWidth = w * 0.065
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.31, h * 0.18),
      Offset(w * 0.21, h * 0.05),
      antennaPaint,
    );
    canvas.drawLine(
      Offset(w * 0.69, h * 0.18),
      Offset(w * 0.79, h * 0.05),
      antennaPaint,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.0, h * 0.39, w * 0.1, h * 0.3),
        Radius.circular(w * 0.045),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.9, h * 0.39, w * 0.1, h * 0.3),
        Radius.circular(w * 0.045),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.24, h * 0.84, w * 0.18, h * 0.15),
        Radius.circular(w * 0.045),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.58, h * 0.84, w * 0.18, h * 0.15),
        Radius.circular(w * 0.045),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(_AndroidLogoPainter old) => old.color != color;
}

/// Logo Windows : 4 carreaux en grille nette.
class _WindowsLogoPainter extends CustomPainter {
  final Color color;
  const _WindowsLogoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final w = size.width;
    final h = size.height;
    final gap = w * 0.1;
    final halfW = (w - gap) / 2;
    final halfH = (h - gap) / 2;
    final r = Radius.circular(w * 0.05);

    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, halfW, halfH), r),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(halfW + gap, 0, halfW, halfH), r),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, halfH + gap, halfW, halfH), r),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(halfW + gap, halfH + gap, halfW, halfH),
        r,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(_WindowsLogoPainter old) => old.color != color;
}

/// Logo Linux : pingouin Tux (silhouette nette).
class _LinuxLogoPainter extends CustomPainter {
  final Color color;
  const _LinuxLogoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final w = size.width;
    final h = size.height;

    // Ailerons gauche & droit
    canvas.save();
    canvas.translate(w * 0.18, h * 0.57);
    canvas.rotate(0.35);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: w * 0.16, height: h * 0.36),
      paint,
    );
    canvas.restore();

    canvas.save();
    canvas.translate(w * 0.82, h * 0.57);
    canvas.rotate(-0.35);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: w * 0.16, height: h * 0.36),
      paint,
    );
    canvas.restore();

    // Corps ovale
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.62),
        width: w * 0.62,
        height: h * 0.58,
      ),
      paint,
    );

    // Ventre clair
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.66),
        width: w * 0.38,
        height: h * 0.38,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );

    // Tête ronde
    canvas.drawCircle(Offset(w * 0.5, h * 0.25), w * 0.22, paint);

    // Yeux blancs + pupilles
    final eyePaint = Paint()..color = Colors.white;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.42, h * 0.22),
        width: w * 0.1,
        height: h * 0.13,
      ),
      eyePaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.58, h * 0.22),
        width: w * 0.1,
        height: h * 0.13,
      ),
      eyePaint,
    );

    final pupilPaint = Paint()..color = const Color(0xFF0A1428);
    canvas.drawCircle(Offset(w * 0.43, h * 0.23), w * 0.032, pupilPaint);
    canvas.drawCircle(Offset(w * 0.57, h * 0.23), w * 0.032, pupilPaint);

    // Bec + pattes
    final accentPaint = Paint()..color = const Color(0xFFF59E0B);
    final beak = Path()
      ..moveTo(w * 0.41, h * 0.31)
      ..quadraticBezierTo(w * 0.5, h * 0.27, w * 0.59, h * 0.31)
      ..quadraticBezierTo(w * 0.5, h * 0.4, w * 0.41, h * 0.31)
      ..close();
    canvas.drawPath(beak, accentPaint);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.23, h * 0.85, w * 0.21, h * 0.12),
        Radius.circular(w * 0.06),
      ),
      accentPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.56, h * 0.85, w * 0.21, h * 0.12),
        Radius.circular(w * 0.06),
      ),
      accentPaint,
    );
  }

  @override
  bool shouldRepaint(_LinuxLogoPainter old) => old.color != color;
}

