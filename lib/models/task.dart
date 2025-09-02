class Task {
  final String id;
  final String title;
  final int? minutes; // optional estimate
  final bool done;

  Task({
    required this.id,
    required this.title,
    this.minutes,
    this.done = false,
  });

  Task copyWith({String? id, String? title, int? minutes, bool? done}) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      minutes: minutes ?? this.minutes,
      done: done ?? this.done,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'minutes': minutes,
        'done': done,
      };

  static Task fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as String,
        title: json['title'] as String,
        minutes: json['minutes'] as int?,
        done: json['done'] as bool? ?? false,
      );
}
