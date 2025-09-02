import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Lo-fi, cozy room scene.
/// - [progress] 0..1 drives the sun/moon across the window.
/// - Subtle ambient animation (lamp glow, plant sway, steam) is built-in.
/// - [variant] can tweak palette per room (e.g., 'Study' | 'Reading' | 'Gym').
class LofiRoom extends StatefulWidget {
  final double progress;
  final String? label;
  final String? variant;

  const LofiRoom({
    super.key,
    required this.progress,
    this.label,
    this.variant,
  });

  @override
  State<LofiRoom> createState() => _LofiRoomState();
}

class _LofiRoomState extends State<LofiRoom> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 6))
      ..repeat(); // gentle looping ambient
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) {
          return CustomPaint(
            painter: _LofiPainter(
              progress: widget.progress.clamp(0.0, 1.0),
              ambientT: _ctrl.value, // 0..1 loop
              label: widget.label,
              palette: _paletteFor(widget.variant ?? widget.label ?? 'Study'),
            ),
          );
        },
      ),
    );
  }
}

class _LofiPalette {
  final Color skyA, skyB, wall, windowFrame, building, desk, plant, lamp, accent;
  const _LofiPalette({
    required this.skyA,
    required this.skyB,
    required this.wall,
    required this.windowFrame,
    required this.building,
    required this.desk,
    required this.plant,
    required this.lamp,
    required this.accent,
  });
}

_LofiPalette _paletteFor(String variant) {
  switch (variant.toLowerCase()) {
    case 'reading':
      return const _LofiPalette(
        skyA: Color(0xFF3E4D7B),
        skyB: Color(0xFF151C31),
        wall: Color(0xFF1E2233),
        windowFrame: Color(0xFF2E3550),
        building: Color(0xFF46527A),
        desk: Color(0xFF3A2E2A),
        plant: Color(0xFF3B6B4F),
        lamp: Color(0xFFFFE5A8),
        accent: Color(0xFFB9C7FF),
      );
    case 'gym':
      return const _LofiPalette(
        skyA: Color(0xFF6C7FA6),
        skyB: Color(0xFF2B3550),
        wall: Color(0xFF1C2234),
        windowFrame: Color(0xFF2A3048),
        building: Color(0xFF43506F),
        desk: Color(0xFF2F2D2E),
        plant: Color(0xFF4E7A5B),
        lamp: Color(0xFFFFE3A1),
        accent: Color(0xFFFFB070),
      );
    default: // study
      return const _LofiPalette(
        skyA: Color(0xFF6FA8D6), // dusk gradient top
        skyB: Color(0xFF2A3B64), // dusk gradient bottom
        wall: Color(0xFF22283B),
        windowFrame: Color(0xFF374467),
        building: Color(0xFF586894),
        desk: Color(0xFF3B2E2A),
        plant: Color(0xFF4F7D62),
        lamp: Color(0xFFFFE39A),
        accent: Color(0xFFB5D7FF),
      );
  }
}

class _LofiPainter extends CustomPainter {
  final double progress; // 0..1 session progress
  final double ambientT; // 0..1 looping
  final String? label;
  final _LofiPalette palette;

  _LofiPainter({
    required this.progress,
    required this.ambientT,
    required this.palette,
    required this.label,
  });

  // Helper to get 0..255 components without using deprecated getters
  int _r(Color c) => (c.toARGB32() >> 16) & 0xFF;
  int _g(Color c) => (c.toARGB32() >> 8) & 0xFF;
  int _b(Color c) => c.toARGB32() & 0xFF;

  @override
  void paint(Canvas canvas, Size size) {
    // BG wall gradient
    final wallRect = Offset.zero & size;
    final wallPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, 0), Offset(0, size.height),
        [
          Color.fromRGBO(_r(palette.wall), _g(palette.wall), _b(palette.wall), 0.95),
          Color.fromRGBO(_r(palette.wall), _g(palette.wall), _b(palette.wall), 1.0),
        ],
      );
    canvas.drawRect(wallRect, wallPaint);

    // Window frame area
    final win = Rect.fromLTWH(size.width * 0.1, size.height * 0.08, size.width * 0.6, size.height * 0.55);
    _drawWindow(canvas, win, size);

    // Desk
    _drawDesk(canvas, size);

    // Lamp (with soft animated glow)
    _drawLamp(canvas, size);

    // Plant with gentle sway
    _drawPlant(canvas, size);

    // Mug & steam
    _drawMug(canvas, size);

    // Optional label
    if (label != null && label!.isNotEmpty) {
      final tp = TextPainter(
        text: TextSpan(
          text: label!,
          style: const TextStyle(
            color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 14, letterSpacing: 0.3,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: size.width);
      tp.paint(canvas, Offset(win.left, win.bottom + 8));
    }
  }

  void _drawWindow(Canvas canvas, Rect win, Size size) {
    // Sky gradient shifts slightly with progress (day->night)
    final dayA = palette.skyA;
    final dayB = palette.skyB;
    final nightA = const Color(0xFF1B223A);
    final nightB = const Color(0xFF0D1426);
    final skyTop = Color.lerp(dayA, nightA, progress)!;
    final skyBot = Color.lerp(dayB, nightB, progress)!;

    final sky = Paint()
      ..shader = ui.Gradient.linear(
        win.topCenter, win.bottomCenter,
        [skyTop, skyBot],
      );

    // Frame
    final frame = RRect.fromRectAndRadius(win, const Radius.circular(12));
    canvas.drawRRect(frame, Paint()..color = palette.windowFrame);

    final inner = win.deflate(8);
    final innerR = RRect.fromRectAndRadius(inner, const Radius.circular(8));
    canvas.drawRRect(innerR, sky);

    // Simple skyline
    final buildingPaint = Paint()
      ..color = Color.fromRGBO(_r(palette.building), _g(palette.building), _b(palette.building), 0.85);
    final groundY = inner.bottom - inner.height * 0.25;
    final randHeights = [0.35, 0.28, 0.42, 0.30, 0.37, 0.26, 0.34, 0.40];
    final count = 8;
    final w = inner.width / count;
    for (int i = 0; i < count; i++) {
      final h = inner.height * randHeights[i % randHeights.length];
      final r = Rect.fromLTWH(inner.left + i * w + 4, groundY - h, w - 8, h);
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(3)), buildingPaint);
    }

    // Sun / moon moves across with progress
    final pathY = inner.top + inner.height * 0.35;
    final x = ui.lerpDouble(inner.left + 16, inner.right - 16, progress)!;
    final y = pathY + math.sin(progress * math.pi) * (inner.height * 0.12); // small arc
    final isNight = progress > 0.6;
    final bodyPaint = Paint()
      ..color = isNight ? const Color(0xFFF5F3C6) : const Color(0xFFFFD27A);

    canvas.drawCircle(Offset(x, y), isNight ? 6 : 8, bodyPaint);

    // Stars appear at night
    if (isNight) {
      final star = Paint()..color = const Color.fromRGBO(255, 255, 255, 0.8);
      for (final s in [
        Offset(inner.left + inner.width * .18, inner.top + inner.height * .22),
        Offset(inner.left + inner.width * .42, inner.top + inner.height * .18),
        Offset(inner.left + inner.width * .66, inner.top + inner.height * .26),
        Offset(inner.left + inner.width * .32, inner.top + inner.height * .30),
      ]) {
        canvas.drawCircle(s, 1.5, star);
      }
    }

    // Window mullions
    final mull = Paint()
      ..color = Color.fromRGBO(_r(palette.windowFrame), _g(palette.windowFrame), _b(palette.windowFrame), 0.9)
      ..strokeWidth = 2;
    canvas.drawLine(Offset(inner.center.dx, inner.top + 2), Offset(inner.center.dx, inner.bottom - 2), mull);
    canvas.drawLine(Offset(inner.left + 2, inner.center.dy), Offset(inner.right - 2, inner.center.dy), mull);
  }

  void _drawDesk(Canvas canvas, Size size) {
    final deskTop = size.height * 0.72;
    final desk = Rect.fromLTWH(size.width * 0.06, deskTop, size.width * 0.88, size.height * 0.12);
    final deskPaint = Paint()..color = palette.desk;
    canvas.drawRRect(RRect.fromRectAndRadius(desk, const Radius.circular(10)), deskPaint);

    // Laptop
    final lap = Rect.fromLTWH(size.width * 0.22, deskTop - 70, 180, 110);
    final bezel = Paint()..color = Colors.black87;
    canvas.drawRRect(RRect.fromRectAndRadius(lap, const Radius.circular(8)), bezel);

    final screen = lap.deflate(10);
    final glow = (0.7 + 0.3 * math.sin(ambientT * 2 * math.pi)); // 0.4..1.0
    final screenPaint = Paint()
      ..shader = ui.Gradient.linear(
        screen.topLeft,
        screen.bottomRight,
        [
          Color.fromRGBO(_r(palette.accent), _g(palette.accent), _b(palette.accent), 0.5 * glow),
          const Color.fromRGBO(0, 0, 0, 0.1),
        ],
      );
    canvas.drawRRect(RRect.fromRectAndRadius(screen, const Radius.circular(6)), screenPaint);
  }

  void _drawLamp(Canvas canvas, Size size) {
    final base = Offset(size.width * 0.66, size.height * 0.66);
    final armPaint = Paint()
      ..color = Colors.grey.shade600
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;
    canvas.drawLine(base, base + const Offset(-30, -25), armPaint);
    final head = base + const Offset(-44, -42);
    canvas.drawCircle(head, 10, Paint()..color = Colors.grey.shade500);

    // Glow (animated)
    final pulse = (0.5 + 0.5 * math.sin(ambientT * 2 * math.pi)); // 0..1
    final r = ui.lerpDouble(40, 58, pulse)!;
    final glow = Paint()
      ..shader = ui.Gradient.radial(
        head,
        r,
        [
          Color.fromRGBO(_r(palette.lamp), _g(palette.lamp), _b(palette.lamp), 0.28),
          Colors.transparent,
        ],
      );
    canvas.drawCircle(head, r, glow);
  }

  void _drawPlant(Canvas canvas, Size size) {
    final base = Offset(size.width * 0.12, size.height * 0.78);
    final sway = math.sin(ambientT * 2 * math.pi) * 0.15; // -0.15..0.15 radians

    final stem = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(
        base.dx + 30 * math.cos(sway),
        base.dy - 50,
        base.dx + 10 * math.cos(sway),
        base.dy - 100,
      );
    final stemPaint = Paint()
      ..color = palette.plant
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    canvas.drawPath(stem, stemPaint);

    // A couple of simple leaves
    void leaf(Offset p, double a, double len) {
      final path = Path()
        ..moveTo(p.dx, p.dy)
        ..quadraticBezierTo(
          p.dx + len * math.cos(a - 0.6),
          p.dy - len * math.sin(a - 0.6),
          p.dx + len * math.cos(a),
          p.dy - len * math.sin(a),
        )
        ..quadraticBezierTo(
          p.dx + len * math.cos(a + 0.6),
          p.dy - len * math.sin(a + 0.6),
          p.dx, p.dy,
        );
      canvas.drawPath(
        path,
        Paint()
          ..color = Color.fromRGBO(_r(palette.plant), _g(palette.plant), _b(palette.plant), 0.9),
      );
    }

    leaf(base + const Offset(6, -40), math.pi / 3 + sway, 28);
    leaf(base + const Offset(10, -70), math.pi / 2.2 + sway, 30);

    // Pot
    final pot = RRect.fromRectAndRadius(
      Rect.fromLTWH(base.dx - 18, base.dy - 10, 36, 24),
      const Radius.circular(6),
    );
    canvas.drawRRect(pot, Paint()..color = Colors.brown.shade400);
  }

  void _drawMug(Canvas canvas, Size size) {
    final mug = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.48, size.height * 0.69, 26, 26),
      const Radius.circular(6),
    );
    canvas.drawRRect(mug, Paint()..color = const Color.fromRGBO(255, 255, 255, 0.9));
    // handle
    final handle = Path()
      ..addArc(
        Rect.fromCircle(center: Offset(size.width * 0.48 + 26, size.height * 0.70 + 10), radius: 8),
        -math.pi / 2,
        math.pi,
      );
    canvas.drawPath(
      handle,
      Paint()
        ..color = const Color.fromRGBO(255, 255, 255, 0.9)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );

    // steam (wavy)
    final t = ambientT * 2 * math.pi;
    for (int i = 0; i < 3; i++) {
      final x = size.width * 0.48 + 10 + i * 4;
      final path = Path();
      for (double dy = 0; dy < 24; dy += 4) {
        final off = math.sin(t + dy / 10 + i) * 2;
        final p = Offset(x + off, size.height * 0.69 - dy);
        if (dy == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color.fromRGBO(255, 255, 255, 0.35)
          ..strokeWidth = 1.4
          ..style = PaintingStyle.stroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LofiPainter old) =>
      old.progress != progress || old.ambientT != ambientT || old.palette != palette || old.label != label;
}
