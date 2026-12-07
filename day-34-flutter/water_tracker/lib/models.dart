// One drink of water, logged with the time it was drunk.
class WaterEntry {
  WaterEntry({required this.id, required this.time, required this.ml});

  final DateTime time;

  // Millilitres, e.g. 250 for a glass, 500 for a bottle.
  final int ml;
  final String id;

  WaterEntry copyWith({DateTime? time, int? ml}) {
    return WaterEntry(id: id, time: time ?? this.time, ml: ml ?? this.ml);
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'time': time.toIso8601String(), 'ml': ml};
  }

  factory WaterEntry.fromJson(Map<String, dynamic> json) {
    return WaterEntry(
      id: json['id'] as String,
      time: DateTime.parse(json['time'] as String),
      ml: json['ml'] as int,
    );
  }
}

bool sameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

// Total millilitres drunk on one day.
int dayTotal(List<WaterEntry> entries, DateTime day) {
  var total = 0;
  for (final entry in entries) {
    if (sameDay(entry.time, day)) total += entry.ml;
  }
  return total;
}

// Totals for the last 7 days, oldest first, so the chart reads left to right.
List<int> lastSevenDayTotals(List<WaterEntry> entries, DateTime today) {
  final day = DateTime(today.year, today.month, today.day);
  final totals = <int>[];
  for (var i = 6; i >= 0; i--) {
    totals.add(dayTotal(entries, day.subtract(Duration(days: i))));
  }
  return totals;
}

// How many days in a row the goal was met, counting back from today.
// If today is not met yet, yesterday still counts.
int currentStreak(List<WaterEntry> entries, int goalMl, DateTime today) {
  final day = DateTime(today.year, today.month, today.day);
  var streak = 0;
  var cursor = day;
  // Today not finished yet, so start from yesterday if today is short.
  if (dayTotal(entries, cursor) < goalMl) {
    cursor = cursor.subtract(const Duration(days: 1));
  }
  while (dayTotal(entries, cursor) >= goalMl) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return streak;
}

// "1.5 L" for 1500, "750 ml" below a litre — easier to read at a glance.
String formatMl(int ml) {
  if (ml >= 1000) {
    final litres = ml / 1000;
    final text = litres == litres.truncateToDouble()
        ? litres.toStringAsFixed(0)
        : litres.toStringAsFixed(1);
    return '$text L';
  }
  return '$ml ml';
}

String formatTime(DateTime time) {
  final hour24 = time.hour;
  final period = hour24 >= 12 ? 'PM' : 'AM';
  var hour12 = hour24 % 12;
  if (hour12 == 0) hour12 = 12;
  return '$hour12:${time.minute.toString().padLeft(2, '0')} $period';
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
