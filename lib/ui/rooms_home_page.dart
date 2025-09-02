// lib/ui/rooms_home_page.dart
import 'package:flutter/material.dart';
import '../data/room_repository.dart';
import '../domain/room.dart';
import '../features/rooms/room_tile.dart';
import '../features/rooms/room_session_page.dart';

// Shelter grid tunables
const _cellW = 180.0;   // visual width of a square room
const _cellH = 120.0;   // visual “height box” for layout only
const _floorGap = 26.0; // gap between floors
const _canvasPad = 120.0;

/// Helper: per-floor rule — either two squares (gridW=1) OR one rectangle (gridW=2).
bool _isFloorValid(Iterable<Room> roomsOnFloor) {
  final units = roomsOnFloor.fold<int>(0, (s, r) => s + r.gridW);
  final hasRect = roomsOnFloor.any((r) => r.gridW >= 2);
  if (hasRect && roomsOnFloor.length > 1) return false;
  return units <= 2;
}

class RoomsHomePage extends StatefulWidget {
  const RoomsHomePage({super.key});

  @override
  State<RoomsHomePage> createState() => _RoomsHomePageState();
}

class _RoomsHomePageState extends State<RoomsHomePage> {
  final _repo = RoomRepository();
  List<Room>? _rooms;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rooms = await _repo.loadRooms();
    setState(() => _rooms = rooms);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rooms = _rooms;
    if (rooms == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Validate floors defensively (dev overlay only)
    final floorsMap = <int, List<Room>>{};
    for (final r in rooms) {
      floorsMap.putIfAbsent(r.gridY, () => []).add(r);
    }
    assert(() {
      for (final entry in floorsMap.entries) {
        if (!_isFloorValid(entry.value)) {
          debugPrint('⚠️ Invalid floor ${entry.key}: only two squares or one rectangle allowed.');
        }
      }
      return true;
    }());

    // grid bounds
    int minGX = rooms.map((r) => r.gridX).fold(0, (a, b) => a < b ? a : b);
    int maxGX = rooms.map((r) => r.gridX + (r.gridW - 1)).fold(0, (a, b) => a > b ? a : b);
    int minGY = rooms.map((r) => r.gridY).fold(0, (a, b) => a < b ? a : b);
    int maxGY = rooms.map((r) => r.gridY + (r.gridH - 1)).fold(0, (a, b) => a > b ? a : b);

    final cols = (maxGX - minGX + 1).clamp(1, 999);
    final floors = (maxGY - minGY + 1).clamp(1, 999);
    final canvasW = cols * _cellW + _canvasPad * 2;
    final canvasH = floors * (_cellH + _floorGap) + _canvasPad * 2;

    return Scaffold(
      appBar: AppBar(title: const Text('Your Spaces')),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [theme.colorScheme.surface, theme.colorScheme.surfaceContainer],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
              child: SizedBox(
                width: canvasW,
                height: canvasH,
                child: Stack(
                  children: [
                    // floor rails
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _FloorsBackdrop(floors: floors, minGridY: minGY, canvasPad: _canvasPad),
                      ),
                    ),

                    // rooms
                    for (final room in rooms)
                      Positioned(
                        left: _canvasPad + (room.gridX - minGX) * _cellW,
                        top:  _canvasPad + (room.gridY - minGY) * (_cellH + _floorGap),
                        child: GestureDetector(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => RoomSessionPage(roomId: room.id, duration: _deriveDuration(room))),
                          ),
                          child: RoomTile(
                            name: room.name,
                            isNight: room.theme.contains('night'),
                            width: room.gridW * _cellW, // 1× or 2×
                            depth: 88,
                            height: 120,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: _BuildMenu(onAddSquare: _addSquare, onUpgradeToRectangle: _upgradeOne),
    );
  }

  Duration _deriveDuration(Room room) {
    final minutes = (room.settings['pomodoroMinutes'] as int?) ?? 25;
    return Duration(minutes: minutes);
  }

  // === Simple build/upgrade demos ===

  void _addSquare() async {
    final rooms = List<Room>.from(_rooms!);
    // find lowest floor that can accept another square
    final floors = <int, List<Room>>{};
    for (final r in rooms) {
      floors.putIfAbsent(r.gridY, () => []).add(r);
    }
    int targetFloor = 0;
    while (true) {
      final list = floors[targetFloor] ?? [];
      final validIfAdded = _isFloorValid([...list, Room(id: 'new_$targetFloor', name: 'New Room', type: RoomType.focus, position: const Offset(0,0), gridX: list.length, gridY: targetFloor, gridW: 1, gridH: 1, theme: 'lofi_day')]);
      if (validIfAdded) break;
      targetFloor++;
    }
    final x = (floors[targetFloor]?.length ?? 0) % 2;
    rooms.add(Room(
      id: 'room_${DateTime.now().millisecondsSinceEpoch}',
      name: 'New Room',
      type: RoomType.focus,
      position: const Offset(0, 0),
      gridX: x,
      gridY: targetFloor,
      gridW: 1,
      gridH: 1,
      theme: 'lofi_day',
    ));
    await _repo.saveRooms(rooms);
    setState(() => _rooms = rooms);
  }

  void _upgradeOne() async {
    final rooms = List<Room>.from(_rooms!);
    if (rooms.isEmpty) return;
    // pick the first floor that has only squares and turn them into a single rectangle
    final floors = <int, List<Room>>{};
    for (final r in rooms) {
      floors.putIfAbsent(r.gridY, () => []).add(r);
    }
    for (final entry in floors.entries) {
      final list = entry.value;
      final hasRect = list.any((r) => r.gridW >= 2);
      if (!hasRect && list.isNotEmpty) {
        // collapse to one rectangle at gridX=0
        final first = list.first;
        rooms.removeWhere((r) => r.gridY == entry.key);
        rooms.add(Room(
          id: first.id,
          name: first.name,
          type: first.type,
          position: first.position,
          gridX: 0,
          gridY: entry.key,
          gridW: 2,
          gridH: 1,
          theme: first.theme,
          settings: first.settings,
        ));
        await _repo.saveRooms(rooms);
        setState(() => _rooms = rooms);
        return;
      }
    }
  }
}

class _FloorsBackdrop extends CustomPainter {
  final int floors;
  final int minGridY;
  final double canvasPad;
  const _FloorsBackdrop({required this.floors, required this.minGridY, required this.canvasPad});

  @override
  void paint(Canvas c, Size s) {
    final railPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = const Color(0x22000000);

    for (var i = 0; i < floors; i++) {
      final y = canvasPad + i * (_cellH + _floorGap) + _cellH + 4;
      c.drawLine(Offset(0, y), Offset(s.width, y), railPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BuildMenu extends StatelessWidget {
  final VoidCallback onAddSquare;
  final VoidCallback onUpgradeToRectangle;
  const _BuildMenu({required this.onAddSquare, required this.onUpgradeToRectangle});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FloatingActionButton.extended(
          heroTag: 'add',
          onPressed: onAddSquare,
          label: const Text('Add Square'),
          icon: const Icon(Icons.add_box_outlined),
        ),
        const SizedBox(height: 12),
        FloatingActionButton.extended(
          heroTag: 'up',
          onPressed: onUpgradeToRectangle,
          label: const Text('Upgrade → Rectangle'),
          icon: const Icon(Icons.auto_awesome),
        ),
      ],
    );
  }
}
