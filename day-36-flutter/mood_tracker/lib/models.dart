// One mood entry for one day, with an optional note and a few tags.
class MoodEntry {
  MoodEntry({
    required this.id,
    required this.date,
    required this.level,
    this.note = '',
    this.tags = const [],
  });

  // The day this entry is for, time set to midnight.
  final DateTime date;

  // 1 = Bad, 2 = Low, 3 = Okay, 4 = Good, 5 = Great.
  final int level;
  final String note;
  final List<String> tags;
  final String id;

  MoodEntry copyWith({
    DateTime? date,
    int? level,
    String? note,
    List<String>? tags,
  }) {
    return MoodEntry(
      id: id,
      date: date ?? this.date,
      level: level ?? this.level,
      note: note ?? this.note,
      tags: tags ?? this.tags,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'level': level,
      'note': note,
      'tags': tags,
    };
  }

  factory MoodEntry.fromJson(Map<String, dynamic> json) {
    return MoodEntry(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      level: json['level'] as int,
      note: json['note'] as String? ?? '',
      tags: (json['tags'] as List<dynamic>? ?? [])
          .map((t) => t as String)
          .toList(),
    );
  }
}

// The five moods, in order from worst to best.
const moodLabels = ['Bad', 'Low', 'Okay', 'Good', 'Great'];

// "Great" for 5, "Okay" for 3. Level outside 1-5 falls back to Okay.
String moodLabel(int level) {
  if (level < 1 || level > 5) return 'Okay';
  return moodLabels[level - 1];
}

bool sameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

// The entry logged for one day, or null if nothing was logged.
MoodEntry? entryForDay(List<MoodEntry> entries, DateTime day) {
  for (final entry in entries) {
    if (sameDay(entry.date, day)) return entry;
  }
  return null;
}

// Average mood over the last 7 days, 0 if nothing was logged.
double weekAverage(List<MoodEntry> entries, DateTime today) {
  final day = DateTime(today.year, today.month, today.day);
  var total = 0;
  var count = 0;
  for (var i = 0; i < 7; i++) {
    final entry = entryForDay(entries, day.subtract(Duration(days: i)));
    if (entry != null) {
      total += entry.level;
      count++;
    }
  }
  if (count == 0) return 0;
  return total / count;
}

// Average mood per day for the last 7 days, oldest first. 0 means no entry.
List<double> lastSevenDayScores(List<MoodEntry> entries, DateTime today) {
  final day = DateTime(today.year, today.month, today.day);
  final scores = <double>[];
  for (var i = 6; i >= 0; i--) {
    final entry = entryForDay(entries, day.subtract(Duration(days: i)));
    scores.add(entry == null ? 0 : entry.level.toDouble());
  }
  return scores;
}

// How many days in a row a mood was logged, counting back from today.
// If today is not logged yet, yesterday still counts.
int currentStreak(List<MoodEntry> entries, DateTime today) {
  final day = DateTime(today.year, today.month, today.day);
  var streak = 0;
  var cursor = day;
  if (entryForDay(entries, cursor) == null) {
    cursor = cursor.subtract(const Duration(days: 1));
  }
  while (entryForDay(entries, cursor) != null) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return streak;
}

// The mood level logged most often, or 0 when there are no entries.
int mostCommonLevel(List<MoodEntry> entries) {
  if (entries.isEmpty) return 0;
  final counts = <int, int>{};
  for (final entry in entries) {
    counts[entry.level] = (counts[entry.level] ?? 0) + 1;
  }
  var best = 0;
  var bestCount = 0;
  for (final level in counts.keys) {
    if (counts[level]! > bestCount) {
      bestCount = counts[level]!;
      best = level;
    }
  }
  return best;
}

// "3.8" for the week average, shown with one decimal place.
String formatAverage(double value) {
  return value.toStringAsFixed(1);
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

// "Fri, 5 Dec" — short enough for the chart labels.
String formatShortDate(DateTime date) {
  return '${weekdays[date.weekday - 1]}, ${date.day} ${_months[date.month - 1]}';
}

// Tags to pick from when logging a mood.
const moodTags = [
  'Study',
  'Family',
  'Friends',
  'Health',
  'Sleep',
  'Weather',
  'Work',
  'Exercise',
];
