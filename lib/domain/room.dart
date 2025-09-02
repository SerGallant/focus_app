// lib/domain/room.dart
import 'dart:convert';
import 'package:flutter/material.dart';

enum RoomType { focus, reading, habit, breakRoom }

@immutable
class Room {
  final String id;
  final String name;
  final RoomType type;

  /// Absolute map position (legacy / freeform). Kept for compatibility.
  final Offset position;

  /// Grid placement for a Fallout-Shelter style layout.
  /// gridX: column (left→right), gridY: floor (top=0, down increases)
  /// gridW/gridH: size in grid cells (e.g., 2x1 room)
  final int gridX;
  final int gridY;
  final int gridW;
  final int gridH;

  final String theme;                // e.g., "lofi_day", "lofi_night"
  final List<RoomProp> props;        // decorative/interactive items
  final Map<String, dynamic> settings; // room-specific behavior

  const Room({
    required this.id,
    required this.name,
    required this.type,
    required this.position,
    required this.theme,
    this.gridX = 0,
    this.gridY = 0,
    this.gridW = 2,
    this.gridH = 1,
    this.props = const [],
    this.settings = const {},
  });

  Room copyWith({
    String? name,
    RoomType? type,
    Offset? position,
    int? gridX,
    int? gridY,
    int? gridW,
    int? gridH,
    String? theme,
    List<RoomProp>? props,
    Map<String, dynamic>? settings,
  }) {
    return Room(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      position: position ?? this.position,
      gridX: gridX ?? this.gridX,
      gridY: gridY ?? this.gridY,
      gridW: gridW ?? this.gridW,
      gridH: gridH ?? this.gridH,
      theme: theme ?? this.theme,
      props: props ?? this.props,
      settings: settings ?? this.settings,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.name,
        'position': {'x': position.dx, 'y': position.dy},
        'gridX': gridX,
        'gridY': gridY,
        'gridW': gridW,
        'gridH': gridH,
        'theme': theme,
        'props': props.map((p) => p.toJson()).toList(),
        'settings': settings,
      };

  factory Room.fromJson(Map<String, dynamic> j) {
    // Back-compat: older saves may not have grid fields.
    final pos = j['position'];
    final hasPos = pos is Map && pos['x'] != null && pos['y'] != null;
    return Room(
      id: j['id'],
      name: j['name'],
      type: RoomType.values.firstWhere((t) => t.name == j['type']),
      position: hasPos
          ? Offset(
              (pos['x'] as num).toDouble(),
              (pos['y'] as num).toDouble(),
            )
          : const Offset(0, 0),
      gridX: (j['gridX'] as num?)?.toInt() ?? 0,
      gridY: (j['gridY'] as num?)?.toInt() ?? 0,
      gridW: (j['gridW'] as num?)?.toInt() ?? 2,
      gridH: (j['gridH'] as num?)?.toInt() ?? 1,
      theme: j['theme'],
      props: (j['props'] as List? ?? [])
          .map((e) => RoomProp.fromJson(e as Map<String, dynamic>))
          .toList(),
      settings: (j['settings'] as Map?)?.cast<String, dynamic>() ?? const {},
    );
  }
}

@immutable
class RoomProp {
  final String id;
  final String kind; // "plant", "lamp", "poster", etc.
  final Offset pos;  // position inside the room coordinate space
  final double scale;
  const RoomProp({
    required this.id,
    required this.kind,
    required this.pos,
    this.scale = 1.0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind,
        'pos': {'x': pos.dx, 'y': pos.dy},
        'scale': scale,
      };

  factory RoomProp.fromJson(Map<String, dynamic> j) => RoomProp(
        id: j['id'],
        kind: j['kind'],
        pos: Offset(
          (j['pos']['x'] as num).toDouble(),
          (j['pos']['y'] as num).toDouble(),
        ),
        scale: (j['scale'] as num?)?.toDouble() ?? 1.0,
      );
}

// Helpers for persistence
String roomsToJson(List<Room> rooms) =>
    jsonEncode(rooms.map((r) => r.toJson()).toList());

List<Room> roomsFromJson(String s) =>
    (jsonDecode(s) as List).map((e) => Room.fromJson(e as Map<String, dynamic>)).toList();
