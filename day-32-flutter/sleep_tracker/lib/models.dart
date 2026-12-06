// One night of sleep.
class SleepEntry {
  SleepEntry({
    required this.id,
    required this.date,
    required this.bedMinutes,
    required this.wakeMinutes,
    required this.quality,
    this.note = '',
  });

  // The date the night started, at midnight.
  final DateTime date;

  // Minutes after midnight, e.g. 23:30 is 1410.
  final int bedMinutes;
  final int wakeMinutes;

  // 1 to 5, how rested the morning felt.
  final int quality;
  final String note;
  final String id;

  // Wake time is usually after midnight, so a wake time earlier than the
  // bedtime means the next morning.
  int get durationMinutes {
    if (wakeMinutes >= bedMinutes) return wakeMinutes - bedMinutes;
    return wakeMinutes + 1440 - bedMinutes;
  }

  double get durationHours => durationMinutes / 60;

  String get durationLabel {
    final hours = durationMinutes ~/ 60;
    final minutes = durationMinutes % 60;
    return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
  }

  SleepEntry copyWith({
    DateTime? date,
    int? bedMinutes,
    int? wakeMinutes,
    int? quality,
    String? note,
  }) {
    return SleepEntry(
      id: id,
      date: date ?? this.date,
      bedMinutes: bedMinutes ?? this.bedMinutes,
      wakeMinutes: wakeMinutes ?? this.wakeMinutes,
      quality: quality ?? this.quality,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'bedMinutes': bedMinutes,
      'wakeMinutes': wakeMinutes,
      'quality': quality,
      'note': note,
    };
  }

  factory SleepEntry.fromJson(Map<String, dynamic> json) {
    return SleepEntry(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      bedMinutes: json['bedMinutes'] as int,
      wakeMinutes: json['wakeMinutes'] as int,
      quality: json['quality'] as int,
      note: json['note'] as String? ?? '',
    );
  }
}

// Minutes after midnight as "11:30 PM".
String formatTimeOfDay(int minutes) {
  final hour24 = minutes ~/ 60;
  final minute = minutes % 60;
  final period = hour24 >= 12 ? 'PM' : 'AM';
  var hour12 = hour24 % 12;
  if (hour12 == 0) hour12 = 12;
  return '$hour12:${minute.toString().padLeft(2, '0')} $period';
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

// "Fri, 5 Dec" — short enough for list rows.
String formatShortDate(DateTime date) {
  return '${weekdays[date.weekday - 1]}, ${date.day} ${_months[date.month - 1]}';
}

// Average sleep over the given nights, in minutes. Returns 0 when empty.
int averageDurationMinutes(List<SleepEntry> entries) {
  if (entries.isEmpty) return 0;
  var total = 0;
  for (final entry in entries) {
    total += entry.durationMinutes;
  }
  return total ~/ entries.length;
}

// Nights from the last 7 days, oldest first, for the chart.
List<SleepEntry> lastSevenNights(List<SleepEntry> entries, DateTime today) {
  final start = DateTime(
    today.year,
    today.month,
    today.day,
  ).subtract(const Duration(days: 6));
  final recent = entries.where((e) => !e.date.isBefore(start)).toList();
  recent.sort((a, b) => a.date.compareTo(b.date));
  return recent;
}
