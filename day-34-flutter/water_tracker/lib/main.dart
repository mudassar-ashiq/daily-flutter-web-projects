import 'package:flutter/material.dart';

import 'models.dart';
import 'sample_data.dart';
import 'water_store.dart';

void main() {
  runApp(const WaterTrackerApp());
}

class WaterTrackerApp extends StatelessWidget {
  const WaterTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Water Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0284C7),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const WaterHomePage(),
    );
  }
}

class WaterHomePage extends StatefulWidget {
  const WaterHomePage({super.key});

  @override
  State<WaterHomePage> createState() => _WaterHomePageState();
}

class _WaterHomePageState extends State<WaterHomePage> {
  final _store = WaterStore();
  List<WaterEntry> _entries = [];
  var _goalMl = 2000;
  var _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var entries = await _store.load();
    final goal = await _store.loadGoal();
    if (entries.isEmpty) {
      entries = sampleEntries();
      await _store.save(entries);
    }
    setState(() {
      _entries = entries;
      _goalMl = goal;
      _loading = false;
    });
  }

  Future<void> _addDrink(int ml) async {
    final entry = WaterEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      time: DateTime.now(),
      ml: ml,
    );
    final updated = [..._entries, entry];
    await _store.save(updated);
    setState(() => _entries = updated);
  }

  Future<void> _deleteEntry(WaterEntry entry) async {
    final updated = _entries.where((e) => e.id != entry.id).toList();
    await _store.save(updated);
    setState(() => _entries = updated);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Removed ${formatMl(entry.ml)} at ${formatTime(entry.time)}',
        ),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            final restored = [..._entries, entry];
            await _store.save(restored);
            setState(() => _entries = restored);
          },
        ),
      ),
    );
  }

  Future<void> _editGoal() async {
    final controller = TextEditingController(text: _goalMl.toString());
    final saved = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Daily goal'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Goal in millilitres',
            suffixText: 'ml',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = int.tryParse(controller.text.trim());
              Navigator.pop(context, value);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved != null && saved >= 500 && saved <= 6000) {
      await _store.saveGoal(saved);
      setState(() => _goalMl = saved);
    }
  }

  Future<void> _addCustomAmount() async {
    final controller = TextEditingController();
    final saved = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Custom amount'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'How much did you drink?',
            suffixText: 'ml',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = int.tryParse(controller.text.trim());
              Navigator.pop(context, value);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (saved != null && saved > 0 && saved <= 2000) {
      await _addDrink(saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final today = DateTime.now();
    final todayTotal = dayTotal(_entries, today);
    final progress = (todayTotal / _goalMl).clamp(0.0, 1.0);
    final streak = currentStreak(_entries, _goalMl, today);
    final weekTotals = lastSevenDayTotals(_entries, today);
    final todayEntries = _entries.where((e) => sameDay(e.time, today)).toList()
      ..sort((a, b) => b.time.compareTo(a.time));
    final goalMet = todayTotal >= _goalMl;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Water Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Change daily goal',
            onPressed: _editGoal,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  SizedBox(
                    width: 160,
                    height: 160,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 160,
                          height: 160,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 12,
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              formatMl(todayTotal),
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            Text(
                              'of ${formatMl(_goalMl)} today',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    goalMet
                        ? 'Goal reached — nice work.'
                        : '${formatMl(_goalMl - todayTotal)} to go today',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    streak > 0
                        ? '$streak day${streak == 1 ? '' : 's'} in a row'
                        : 'No streak yet — drink up to start one',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _addDrink(250),
                  icon: const Icon(Icons.local_drink),
                  label: const Text('Glass · 250 ml'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _addDrink(500),
                  icon: const Icon(Icons.sports_bar),
                  label: const Text('Bottle · 500 ml'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _addCustomAmount,
                  icon: const Icon(Icons.add),
                  label: const Text('Custom'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Last 7 days', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: _DayBar(
                        label:
                            weekdays[today
                                    .subtract(Duration(days: 6 - i))
                                    .weekday -
                                1],
                        total: weekTotals[i],
                        goal: _goalMl,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            "Today's drinks",
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (todayEntries.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Nothing logged yet today.'),
              ),
            )
          else
            ...todayEntries.map(
              (entry) => Card(
                child: ListTile(
                  leading: const Icon(Icons.water_drop),
                  title: Text(formatMl(entry.ml)),
                  subtitle: Text(formatTime(entry.time)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Delete',
                    onPressed: () => _deleteEntry(entry),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.label, required this.total, required this.goal});

  final String label;
  final int total;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final height = (total / goal * 96).clamp(4.0, 96.0);
    final met = total >= goal;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(formatMl(total), style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Container(
          height: height,
          decoration: BoxDecoration(
            color: met
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
