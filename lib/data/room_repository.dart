// lib/data/room_repository.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import '../domain/room.dart';

class RoomRepository {
  static const _kRooms = 'rooms.v1';

  Future<List<Room>> loadRooms() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kRooms);
    if (raw == null) return _defaultRooms();
    try {
      return roomsFromJson(raw);
    } catch (_) {
      return _defaultRooms();
    }
  }

  Future<Room?> getRoomById(String roomId) async {
    final all = await loadRooms();
    try {
      return all.firstWhere((r) => r.id == roomId);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveRooms(List<Room> rooms) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kRooms, roomsToJson(rooms));
  }

  /// Defaults aligned to your rules:
  /// - Floors are stacked top→down (gridY 0,1,2…)
  /// - Each floor can hold either two squares (gridW=1) or one rectangle (gridW=2)
  /// - Start small (squares). Upgrades can turn a square into a rectangle (gridW: 2).
  List<Room> _defaultRooms() => const [
        // Floor 0 (top): two squares
        Room(
          id: 'focus',
          name: 'Focus Room',
          type: RoomType.focus,
          position: Offset(200, 160),
          gridX: 0, gridY: 0, gridW: 1, gridH: 1,
          theme: 'lofi_day',
          settings: {'pomodoroMinutes': 25},
        ),
        Room(
          id: 'reading',
          name: 'Reading Nook',
          type: RoomType.reading,
          position: Offset(360, 200),
          gridX: 1, gridY: 0, gridW: 1, gridH: 1,
          theme: 'lofi_evening',
        ),

        // Floor 1: one rectangle (already upgraded demo)
        Room(
          id: 'habit',
          name: 'Habits Studio',
          type: RoomType.habit,
          position: Offset(360, 360),
          gridX: 0, gridY: 1, gridW: 2, gridH: 1,
          theme: 'lofi_day',
        ),

        // Floor 2: one square
        Room(
          id: 'breakroom',
          name: 'Break Room',
          type: RoomType.breakRoom,
          position: Offset(520, 200),
          gridX: 0, gridY: 2, gridW: 1, gridH: 1,
          theme: 'lofi_night',
        ),
      ];
}
