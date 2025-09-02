// lib/features/rooms/room_tile.dart
import 'package:flutter/material.dart';

/// Faux-isometric “clean slate” room: bare floor + bare walls.
/// Width corresponds to room size: a rectangle is just 2× the square width.
class RoomTile extends StatelessWidget {
  final double width;   // 1× cell = baseWidth; 2× cell = baseWidth * 2
  final double depth;   // visual floor depth
  final double height;  // wall height
  final bool isNight;
  final String name;

  const RoomTile({
    super.key,
    required this.width,
    this.depth = 88,
    this.height = 120,
    this.isNight = false,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    final totalH = depth + height + 20; // a little top padding
    return SizedBox(
      width: width + 24, // side padding
      height: totalH + 12,
      child: CustomPaint(
        painter: _RoomPainter(
          width: width,
          depth: depth,
          height: height,
          isNight: isNight,
          label: name,
          textStyle: Theme.of(context).textTheme.labelMedium,
        ),
      ),
    );
  }
}

class _RoomPainter extends CustomPainter {
  final double width, depth, height;
  final bool isNight;
  final String label;
  final TextStyle? textStyle;

  _RoomPainter({
    required this.width,
    required this.depth,
    required this.height,
    required this.isNight,
    required String label,
    this.textStyle,
  }) : label = label.toUpperCase();

  @override
  void paint(Canvas c, Size size) {
    final translate = Offset((size.width - width) / 2, 10);
    c.translate(translate.dx, translate.dy);

    final cx = width / 2;
    final backEdge = width * 0.32;
    final leftBack = Offset(cx - backEdge / 2, 0);
    final rightBack = Offset(cx + backEdge / 2, 0);
    final leftFront = Offset(0, depth);
    final rightFront = Offset(width, depth);
    final leftBottom = Offset(0, depth + height);
    final rightBottom = Offset(width, depth + height);
    final leftBackBottom = Offset(leftBack.dx, height);
    final rightBackBottom = Offset(rightBack.dx, height);

    // palette
    final wallL = Paint()..color = isNight ? const Color(0xFF1E2433) : const Color(0xFFF7F0E8);
    final wallR = Paint()..color = isNight ? const Color(0xFF1A2030) : const Color(0xFFF3E9DE);
    final floor = Paint()..color = isNight ? const Color(0xFF2A2F3F) : const Color(0xFFEADBCB);
    final outline = Paint()
      ..color = (isNight ? Colors.white70 : const Color(0xFF5F5A57)).withOpacity(.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    // shadow
    final shadow = Paint()
      ..color = Colors.black.withOpacity(0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    final shadowPath = Path()
      ..moveTo(leftFront.dx, leftFront.dy + 6)
      ..lineTo(rightFront.dx, rightFront.dy + 6)
      ..lineTo(rightBottom.dx, rightBottom.dy + 6)
      ..lineTo(leftBottom.dx, leftBottom.dy + 6)
      ..close();
    c.drawPath(shadowPath, shadow);

    // shapes
    final leftWall = Path()
      ..moveTo(leftBack.dx, leftBack.dy)
      ..lineTo(leftFront.dx, leftFront.dy)
      ..lineTo(leftBottom.dx, leftBottom.dy)
      ..lineTo(leftBackBottom.dx, leftBackBottom.dy)
      ..close();
    final rightWall = Path()
      ..moveTo(rightBack.dx, rightBack.dy)
      ..lineTo(rightFront.dx, rightFront.dy)
      ..lineTo(rightBottom.dx, rightBottom.dy)
      ..lineTo(rightBackBottom.dx, rightBackBottom.dy)
      ..close();
    final floorPath = Path()
      ..moveTo(leftBack.dx, leftBack.dy)
      ..lineTo(rightBack.dx, rightBack.dy)
      ..lineTo(rightFront.dx, rightFront.dy)
      ..lineTo(leftFront.dx, leftFront.dy)
      ..close();

    c.drawPath(leftWall, wallL);
    c.drawPath(rightWall, wallR);
    c.drawPath(floorPath, floor);
    c.drawPath(leftWall, outline);
    c.drawPath(rightWall, outline);
    c.drawPath(floorPath, outline);

    // subtle floor slats
    final slats = (width / 24).floor();
    final slatPaint = Paint()
      ..color = (isNight ? Colors.white : const Color(0xFF7C6E63)).withOpacity(.16)
      ..strokeWidth = 1;
    for (int i = 1; i < slats; i++) {
      final t = i / slats;
      final xTop = leftBack.dx + (rightBack.dx - leftBack.dx) * t;
      final xBottom = leftFront.dx + (rightFront.dx - leftFront.dx) * t;
      c.drawLine(Offset(xTop, 0), Offset(xBottom, depth), slatPaint);
    }

    // name chip
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: (textStyle ?? const TextStyle())
            .copyWith(color: isNight ? Colors.white : Colors.black87, fontWeight: FontWeight.w700),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: width);
    final chipPad = const EdgeInsets.symmetric(horizontal: 8, vertical: 4);
    final chipRect = Rect.fromLTWH(8, 8, tp.width + chipPad.horizontal, tp.height + chipPad.vertical);
    final chip = RRect.fromRectAndRadius(chipRect, const Radius.circular(8));
    c.drawRRect(
      chip,
      Paint()
        ..color = (isNight ? Colors.black : Colors.black).withOpacity(.25),
    );
    tp.paint(c, Offset(8 + chipPad.left, 8 + chipPad.top));
  }

  @override
  bool shouldRepaint(covariant _RoomPainter old) =>
      old.width != width || old.depth != depth || old.height != height || old.isNight != isNight || old.label != label;
}
