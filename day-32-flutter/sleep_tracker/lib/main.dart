import 'package:flutter/material.dart';

import 'models.dart';
import 'sample_data.dart';
import 'sleep_store.dart';

void main() {
  runApp(const SleepTrackerApp());
}

class SleepTrackerApp extends StatelessWidget {
  const SleepTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sleep Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F766E),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const SleepHomePage(),
    );
  }
}

class SleepHomePage extends StatefulWidget {
  const SleepHomePage({super.key});

  @override
  State<SleepHomePage> createState() => _SleepHomePageState();
}

class _SleepHomePageState extends State<SleepHomePage> {
  final _store = SleepStore();
  List<SleepEntry> _entries = [];
  var _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var entries = await _store.load();
    if (entries.isEmpty) {
      entries = sampleEntries();
      await _store.save(entries);
    }
    entries.sort((a, b) => b.date.compareTo(a.date));
    setState(() {
      _entries = entries;
      _loading = false;
    });
  }

  Future<void> _saveEntry(SleepEntry entry) async {
    final updated = _entries
        .where((e) => e.id != entry.id && !_sameDay(e.date, entry.date))
        .toList();
    updated.add(entry);
    updated.sort((a, b) => b.date.compareTo(a.date));
    await _store.save(updated);
    setState(() => _entries = updated);
  }

  Future<void> _deleteEntry(SleepEntry entry) async {
    final updated = _entries.where((e) => e.id != entry.id).toList();
    await _store.save(updated);
    setState(() => _entries = updated);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted ${formatShortDate(entry.date)}'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            final restored = [..._entries, entry];
            restored.sort((a, b) => b.date.compareTo(a.date));
            await _store.save(restored);
            setState(() => _entries = restored);
          },
        ),
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Future<void> _openEditor({SleepEntry? entry}) async {
    final saved = await showModalBottomSheet<SleepEntry>(
      context: context,
      isScrollControlled: true,
      builder: (context) => EntrySheet(entry: entry),
    );
    if (saved != null) {
      await _saveEntry(saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final week = lastSevenNights(_entries, DateTime.now());
    final average = averageDurationMinutes(week);

    return Scaffold(
      appBar: AppBar(title: const Text('Sleep Tracker')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              children: [
                _SummaryCard(averageMinutes: average, nights: week.length),
                const SizedBox(height: 16),
                _WeekChart(entries: _entries),
                const SizedBox(height: 24),
                Text('Nights', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                if (_entries.isEmpty)
                  const Text('No nights logged yet. Tap + to add one.')
                else
                  ..._entries.map(
                    (entry) => _EntryTile(
                      entry: entry,
                      onTap: () => _openEditor(entry: entry),
                      onDelete: () => _deleteEntry(entry),
                    ),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(),
        tooltip: 'Log a night',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.averageMinutes, required this.nights});

  final int averageMinutes;
  final int nights;

  @override
  Widget build(BuildContext context) {
    const goalMinutes = 8 * 60;
    final progress = nights == 0
        ? 0.0
        : (averageMinutes / goalMinutes).clamp(0.0, 1.0);
    final averageLabel = averageMinutes == 0
        ? '--'
        : '${averageMinutes ~/ 60}h ${(averageMinutes % 60).toString().padLeft(2, '0')}m';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Average this week',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(averageLabel, style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 4),
            Text(
              '$nights ${nights == 1 ? 'night' : 'nights'} logged · goal 8h a night',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(value: progress),
          ],
        ),
      ),
    );
  }
}

// Simple bar chart for the last seven nights.
class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.entries});

  final List<SleepEntry> entries;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final days = List.generate(
      7,
      (i) => DateTime(
        today.year,
        today.month,
        today.day,
      ).subtract(Duration(days: 6 - i)),
    );
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Last 7 nights',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 140,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: days.map((day) {
                  final entry = entries.where((e) {
                    return e.date.year == day.year &&
                        e.date.month == day.month &&
                        e.date.day == day.day;
                  }).firstOrNull;
                  final minutes = entry?.durationMinutes ?? 0;
                  final height = (minutes / 600 * 96).clamp(4.0, 96.0);
                  final short = minutes < 6 * 60;
                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          entry == null ? '' : entry.durationLabel,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: height,
                          margin: const EdgeInsets.symmetric(horizontal: 5),
                          decoration: BoxDecoration(
                            color: entry == null
                                ? scheme.surfaceContainerHighest
                                : short
                                ? Colors.orange.shade300
                                : scheme.primary,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          weekdays[day.weekday - 1].substring(0, 1),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.entry,
    required this.onTap,
    required this.onDelete,
  });

  final SleepEntry entry;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: const Icon(Icons.bedtime),
        title: Text(formatShortDate(entry.date)),
        subtitle: Text(
          '${formatTimeOfDay(entry.bedMinutes)} – ${formatTimeOfDay(entry.wakeMinutes)}'
          '${entry.note.isEmpty ? '' : '\n${entry.note}'}',
        ),
        isThreeLine: entry.note.isNotEmpty,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  entry.durationLabel,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                _QualityStars(quality: entry.quality, size: 14),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete',
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class _QualityStars extends StatelessWidget {
  const _QualityStars({required this.quality, this.size = 20});

  final int quality;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        return Icon(
          i < quality ? Icons.star : Icons.star_border,
          size: size,
          color: i < quality ? Colors.amber.shade700 : null,
        );
      }),
    );
  }
}

// Bottom sheet for adding or editing one night.
class EntrySheet extends StatefulWidget {
  const EntrySheet({super.key, this.entry});

  final SleepEntry? entry;

  @override
  State<EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends State<EntrySheet> {
  late DateTime _date;
  late int _bedMinutes;
  late int _wakeMinutes;
  late int _quality;
  late final TextEditingController _noteController;
  String? _error;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    _date =
        entry?.date ?? DateTime(yesterday.year, yesterday.month, yesterday.day);
    _bedMinutes = entry?.bedMinutes ?? 23 * 60 + 30;
    _wakeMinutes = entry?.wakeMinutes ?? 7 * 60;
    _quality = entry?.quality ?? 4;
    _noteController = TextEditingController(text: entry?.note ?? '');
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  int get _duration {
    if (_wakeMinutes >= _bedMinutes) return _wakeMinutes - _bedMinutes;
    return _wakeMinutes + 1440 - _bedMinutes;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _pickTime({required bool bedtime}) async {
    final initial = TimeOfDay(
      hour: (bedtime ? _bedMinutes : _wakeMinutes) ~/ 60,
      minute: (bedtime ? _bedMinutes : _wakeMinutes) % 60,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      setState(() {
        final minutes = picked.hour * 60 + picked.minute;
        if (bedtime) {
          _bedMinutes = minutes;
        } else {
          _wakeMinutes = minutes;
        }
      });
    }
  }

  void _save() {
    if (_duration == 0) {
      setState(() => _error = 'Bedtime and wake time are the same.');
      return;
    }
    final entry = SleepEntry(
      id: widget.entry?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      date: _date,
      bedMinutes: _bedMinutes,
      wakeMinutes: _wakeMinutes,
      quality: _quality,
      note: _noteController.text.trim(),
    );
    Navigator.of(context).pop(entry);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.entry == null ? 'Log a night' : 'Edit night',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: const Text('Night of'),
              subtitle: Text(formatShortDate(_date)),
              trailing: TextButton(
                onPressed: _pickDate,
                child: const Text('Change'),
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.bedtime),
              title: const Text('Bedtime'),
              subtitle: Text(formatTimeOfDay(_bedMinutes)),
              trailing: TextButton(
                onPressed: () => _pickTime(bedtime: true),
                child: const Text('Change'),
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.wb_sunny),
              title: const Text('Wake time'),
              subtitle: Text(formatTimeOfDay(_wakeMinutes)),
              trailing: TextButton(
                onPressed: () => _pickTime(bedtime: false),
                child: const Text('Change'),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'How rested did you feel? ($_quality of 5)',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Row(
              children: List.generate(5, (i) {
                return IconButton(
                  onPressed: () => setState(() => _quality = i + 1),
                  icon: Icon(
                    i < _quality ? Icons.star : Icons.star_border,
                    color: i < _quality ? Colors.amber.shade700 : null,
                  ),
                );
              }),
            ),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'e.g. woke up a few times',
              ),
              maxLines: 2,
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _save,
                child: const Text('Save night'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
