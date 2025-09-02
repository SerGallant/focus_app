import 'package:flutter/foundation.dart';

/// Short duration for testing mode.
const Duration kTestDuration = Duration(seconds: 5);

@immutable
class RoomConfig {
  final String title;
  /// Real session length in minutes (used when Test Mode is OFF).
  final int minutes;
  final String? description;

  const RoomConfig({
    required this.title,
    required this.minutes,
    this.description,
  });

  /// Compute the actual duration based on test mode.
  Duration duration(bool isTestMode) =>
      isTestMode ? kTestDuration : Duration(minutes: minutes);
}

const RoomConfig studyRoom = RoomConfig(
  title: 'Study',
  minutes: 25,
  description: 'Classic Pomodoro-length study block.',
);

const RoomConfig readingRoom = RoomConfig(
  title: 'Reading',
  minutes: 20,
  description: 'Quiet reading with shorter sessions.',
);

const RoomConfig gymRoom = RoomConfig(
  title: 'Gym',
  minutes: 30,
  description: 'Workout timer with a bit more time.',
);

const List<RoomConfig> kRooms = [studyRoom, readingRoom, gymRoom];
