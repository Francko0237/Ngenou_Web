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

/// Logo Linux : pingouin Tux en noir et blanc (sans orange).
class _LinuxLogoPainter extends CustomPainter {
  final Color color;
  const _LinuxLogoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final isMuted = color.a < 0.7 ||
        (color.computeLuminance() < 0.45 &&
            (color.r - color.g).abs() < 0.02 &&
            (color.g - color.b).abs() < 0.02);

    if (isMuted) {
      canvas.saveLayer(
        Rect.fromLTWH(0, 0, w, h),
        Paint()..color = const Color(0x8CFFFFFF),
      );
    }

    final blackFill = Paint()
      ..color = const Color(0xFF111827)
      ..style = PaintingStyle.fill;
    final whiteFill = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final silverFill = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..style = PaintingStyle.fill;
    final lightOutline = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.055
      ..strokeJoin = StrokeJoin.round;
    final darkOutline = Paint()
      ..color = const Color(0xFF111827)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.032
      ..strokeJoin = StrokeJoin.round;

    // Ailerons gauche & droit
    canvas.save();
    canvas.translate(w * 0.19, h * 0.57);
    canvas.rotate(0.38);
    final leftWing = Rect.fromCenter(
      center: Offset.zero,
      width: w * 0.18,
      height: h * 0.36,
    );
    canvas.drawOval(leftWing, lightOutline);
    canvas.drawOval(leftWing, blackFill);
    canvas.restore();

    canvas.save();
    canvas.translate(w * 0.81, h * 0.57);
    canvas.rotate(-0.38);
    final rightWing = Rect.fromCenter(
      center: Offset.zero,
      width: w * 0.18,
      height: h * 0.36,
    );
    canvas.drawOval(rightWing, lightOutline);
    canvas.drawOval(rightWing, blackFill);
    canvas.restore();

    // Corps ovale
    final bodyRect = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.61),
      width: w * 0.62,
      height: h * 0.58,
    );
    canvas.drawOval(bodyRect, lightOutline);
    canvas.drawOval(bodyRect, blackFill);

    // Ventre blanc pur
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.64),
        width: w * 0.42,
        height: h * 0.42,
      ),
      whiteFill,
    );

    // Tête ronde noire avec contour clair
    final headCenter = Offset(w * 0.5, h * 0.25);
    final headRadius = w * 0.225;
    canvas.drawCircle(headCenter, headRadius, lightOutline);
    canvas.drawCircle(headCenter, headRadius, blackFill);

    // Yeux blancs + pupilles noires + reflet blanc
    final leftEye = Rect.fromCenter(
      center: Offset(w * 0.42, h * 0.22),
      width: w * 0.115,
      height: h * 0.14,
    );
    final rightEye = Rect.fromCenter(
      center: Offset(w * 0.58, h * 0.22),
      width: w * 0.115,
      height: h * 0.14,
    );
    canvas.drawOval(leftEye, whiteFill);
    canvas.drawOval(rightEye, whiteFill);

    final pupilPaint = Paint()..color = const Color(0xFF0A0F1E);
    canvas.drawCircle(Offset(w * 0.435, h * 0.23), w * 0.036, pupilPaint);
    canvas.drawCircle(Offset(w * 0.565, h * 0.23), w * 0.036, pupilPaint);
    canvas.drawCircle(Offset(w * 0.447, h * 0.214), w * 0.013, whiteFill);
    canvas.drawCircle(Offset(w * 0.577, h * 0.214), w * 0.013, whiteFill);

    // Bec monochrome (gris clair / blanc avec contour noir)
    final beak = Path()
      ..moveTo(w * 0.405, h * 0.305)
      ..quadraticBezierTo(w * 0.5, h * 0.265, w * 0.595, h * 0.305)
      ..quadraticBezierTo(w * 0.5, h * 0.395, w * 0.405, h * 0.305)
      ..close();
    canvas.drawPath(beak, silverFill);
    canvas.drawPath(beak, darkOutline);

    // Pattes monochromes (gris clair / blanc avec contour noir)
    final leftFoot = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.22, h * 0.84, w * 0.22, h * 0.12),
      Radius.circular(w * 0.06),
    );
    final rightFoot = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.56, h * 0.84, w * 0.22, h * 0.12),
      Radius.circular(w * 0.06),
    );
    canvas.drawRRect(leftFoot, silverFill);
    canvas.drawRRect(leftFoot, darkOutline);
    canvas.drawRRect(rightFoot, silverFill);
    canvas.drawRRect(rightFoot, darkOutline);

    if (isMuted) {
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_LinuxLogoPainter old) => old.color != color;
}
