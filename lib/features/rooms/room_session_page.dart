// lib/features/rooms/room_session_page.dart
import 'dart:async';
import 'package:flutter/material.dart';

// FIXED relative paths (two levels up from features/rooms/)
import '../../data/room_repository.dart';
import '../../domain/room.dart';
import '../../ui/room_view.dart';

/// Backward-compatible session page:
/// - Keep using: RoomSessionPage(duration: ..., config: yourOldConfig)
/// - Or navigate by id: RoomSessionPage(roomId: 'focus', duration: Duration(...))
class RoomSessionPage extends StatefulWidget {
  final Duration? duration;
  final String? roomId;
  final Object? config; // adapter for your previous RoomConfig (if any)
  final Room? room;     // direct injection if you already constructed one

  const RoomSessionPage({
    super.key,
    this.duration,
    this.roomId,
    this.config,
    this.room,
  });

  @override
  State<RoomSessionPage> createState() => _RoomSessionPageState();
}

class _RoomSessionPageState extends State<RoomSessionPage> {
  final _repo = RoomRepository();

  Room? _room;
  Duration _sessionTotal = const Duration(minutes: 25);
  Duration _elapsed = Duration.zero;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    _sessionTotal = widget.duration ?? const Duration(minutes: 25);

    Room? resolved = widget.room;
    if (resolved == null && widget.roomId != null) {
      resolved = await _repo.getRoomById(widget.roomId!);
    }
    if (resolved == null && widget.config != null) {
      resolved = _roomFromLegacyConfig(widget.config!);
    }
    resolved ??= (await _repo.getRoomById('focus')) ??
        const Room(
          id: 'focus',
          name: 'Focus Room',
          type: RoomType.focus,
          position: Offset(0, 0),
          theme: 'lofi_day',
        );

    setState(() => _room = resolved);
    _startTimer();
  }

  Room _roomFromLegacyConfig(Object cfg) {
    String name = 'Room';
    String id = 'legacy';
    String theme = 'lofi_day';
    RoomType type = RoomType.focus;
    Map<String, dynamic> settings = {};

    try {
      if (cfg is Map) {
        name = (cfg['title'] ?? cfg['name'] ?? 'Room').toString();
        id = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
        final t = (cfg['type'] ?? '').toString();
        if (t.isNotEmpty) {
          type = RoomType.values.firstWhere(
            (e) => e.name.toLowerCase() == t.toLowerCase(),
            orElse: () => RoomType.focus,
          );
        }
        theme = (cfg['theme'] ?? _themeFromTitle(name)).toString();
        final dur = cfg['duration'];
        if (dur is int) settings['pomodoroMinutes'] = dur;
      } else {
        final s = cfg.toString();
        if (s.contains('title:')) {
          final t = RegExp(r'title:\s*([^,)\]]+)').firstMatch(s)?.group(1);
          if (t != null) name = t.trim();
        }
        if (s.contains('duration:')) {
          final d = RegExp(r'duration:\s*([0-9]+)').firstMatch(s)?.group(1);
          if (d != null) settings['pomodoroMinutes'] = int.tryParse(d) ?? 25;
        }
        theme = _themeFromTitle(name);
        id = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
      }
    } catch (_) {/* noop */ }

    return Room(
      id: id,
      name: name,
      type: type,
      position: const Offset(0, 0),
      theme: theme,
      settings: settings,
    );
  }

  String _themeFromTitle(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('night') || lower.contains('evening')) return 'lofi_night';
    return 'lofi_day';
  }

  void _startTimer() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        _elapsed += const Duration(seconds: 1);
        if (_elapsed >= _sessionTotal) {
          _elapsed = _sessionTotal;
          t.cancel();
          // TODO: trigger your existing complete sound/notification if you have one
        }
      });
    });
  }

  double get _progress => _sessionTotal.inSeconds == 0
      ? 0
      : (_elapsed.inSeconds / _sessionTotal.inSeconds).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final room = _room;
    if (room == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(room.name),
        actions: [
          IconButton(
            tooltip: 'Reset',
            onPressed: () {
              setState(() {
                _elapsed = Duration.zero;
                _startTimer();
              });
            },
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
      body: RoomView(
        room: room,
        progress: _progress,
        overlay: _SessionOverlay(
          total: _sessionTotal,
          elapsed: _elapsed,
          onToggle: _toggleTimer,
          running: _ticker?.isActive == true,
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Customization coming soon ✨')),
          );
        },
        child: const Icon(Icons.tune),
      ),
    );
  }

  void _toggleTimer() {
    if (_ticker?.isActive == true) {
      _ticker?.cancel();
    } else {
      _startTimer();
    }
    setState(() {});
  }
}

class _SessionOverlay extends StatelessWidget {
  final Duration total;
  final Duration elapsed;
  final VoidCallback onToggle;
  final bool running;

  const _SessionOverlay({
    required this.total,
    required this.elapsed,
    required this.onToggle,
    required this.running,
  });

  @override
  Widget build(BuildContext context) {
    final remain = total - elapsed;
    final mm = remain.inMinutes.remainder(60).toString().padLeft(2, '0');
    final ss = remain.inSeconds.remainder(60).toString().padLeft(2, '0');

    return IgnorePointer(
      ignoring: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 16.0),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color.fromRGBO(0, 0, 0, 0.35),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$mm:$ss',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  onPressed: onToggle,
                  color: Colors.white,
                  icon: Icon(running ? Icons.pause : Icons.play_arrow),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
