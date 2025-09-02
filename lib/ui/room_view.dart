// lib/ui/room_view.dart
import 'package:flutter/material.dart';
import '../domain/room.dart';

class RoomView extends StatelessWidget {
  final Room room;
  final double progress; // 0..1
  final Widget? overlay;
  const RoomView({
    super.key,
    required this.room,
    this.progress = 0,
    this.overlay,
  });

  @override
  Widget build(BuildContext context) {
    final isNight = room.theme.contains('night');
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isNight
              ? const [Color(0xFF0E1525), Color(0xFF19233A)]
              : const [Color(0xFFFBF7EF), Color(0xFFEFE7DA)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.bottomCenter,
            child: _LofiBackdrop(isNight: isNight),
          ),
          Positioned(
            right: 24,
            top: 24,
            child: Opacity(
              opacity: 0.6 + 0.4 * (1 - progress.clamp(0, 1)),
              child: Icon(
                isNight ? Icons.nightlight : Icons.wb_sunny,
                size: 28,
                color: isNight ? Colors.white70 : Colors.orange.shade700,
              ),
            ),
          ),
          if (overlay != null) Positioned.fill(child: overlay!),
        ],
      ),
    );
  }
}

class _LofiBackdrop extends StatelessWidget {
  final bool isNight;
  const _LofiBackdrop({required this.isNight});

  @override
  Widget build(BuildContext context) {
    final desk = Container(
      height: 88,
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        // avoid deprecated withOpacity — set alpha explicitly
        color: (isNight ? Colors.blueGrey.shade800 : Colors.brown.shade200)
            .withAlpha((0.6 * 255).round()),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(blurRadius: 10, offset: Offset(0, -2))],
      ),
    );

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          height: 140,
          margin: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: isNight
                ? const Color(0xFF1B2436)
                : const Color(0xFFF0E7D9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Stack(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 20.0),
                  child: Icon(Icons.table_bar, size: 36),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 24.0),
                  // replaced Icons.lamp
                  child: Icon(Icons.lightbulb_outline, size: 30),
                ),
              ),
            ],
          ),
        ),
        desk,
      ],
    );
  }
}
