import 'package:flutter/material.dart';

import 'models.dart';
import 'mood_store.dart';
import 'sample_data.dart';

void main() {
  runApp(const MoodTrackerApp());
}

class MoodTrackerApp extends StatelessWidget {
  const MoodTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mood Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00695C)),
        useMaterial3: true,
      ),
      home: const MoodHomePage(),
    );
  }
}

// Colours and icons for the five moods, worst to best.
const _moodColours = [
  Color(0xFFC62828),
  Color(0xFFEF6C00),
  Color(0xFFF9A825),
  Color(0xFF7CB342),
  Color(0xFF2E7D32),
];

const _moodIcons = [
  Icons.sentiment_very_dissatisfied,
  Icons.sentiment_dissatisfied,
  Icons.sentiment_neutral,
  Icons.sentiment_satisfied,
  Icons.sentiment_very_satisfied,
];

class MoodHomePage extends StatefulWidget {
  const MoodHomePage({super.key});

  @override
  State<MoodHomePage> createState() => _MoodHomePageState();
}

class _MoodHomePageState extends State<MoodHomePage> {
  final _store = MoodStore();
  final _noteController = TextEditingController();
  final _scrollController = ScrollController();

  List<MoodEntry> _entries = [];
  bool _loaded = false;

  // The form state. When _editing is set, saving updates that entry.
  int _selectedLevel = 0;
  final Set<String> _selectedTags = {};
  MoodEntry? _editing;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    var entries = await _store.load();
    if (entries.isEmpty) {
      entries = sampleEntries(DateTime.now());
      await _store.save(entries);
    }
    entries.sort((a, b) => b.date.compareTo(a.date));
    setState(() {
      _entries = entries;
      _loaded = true;
    });
    _loadTodayIntoForm();
  }

  void _loadTodayIntoForm() {
    final today = entryForDay(_entries, DateTime.now());
    if (today != null) _fillForm(today);
  }

  void _fillForm(MoodEntry entry) {
    setState(() {
      _editing = entry;
      _selectedLevel = entry.level;
      _noteController.text = entry.note;
      _selectedTags
        ..clear()
        ..addAll(entry.tags);
    });
  }

  void _clearForm() {
    setState(() {
      _editing = null;
      _selectedLevel = 0;
      _noteController.clear();
      _selectedTags.clear();
    });
  }

  Future<void> _saveEntry() async {
    if (_selectedLevel == 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Pick a mood first')));
      return;
    }
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    final updated = List<MoodEntry>.from(_entries);
    if (_editing != null) {
      final index = updated.indexWhere((e) => e.id == _editing!.id);
      updated[index] = _editing!.copyWith(
        level: _selectedLevel,
        note: _noteController.text.trim(),
        tags: _selectedTags.toList(),
      );
    } else {
      updated.add(
        MoodEntry(
          id: 'entry-${now.millisecondsSinceEpoch}',
          date: day,
          level: _selectedLevel,
          note: _noteController.text.trim(),
          tags: _selectedTags.toList(),
        ),
      );
    }
    updated.sort((a, b) => b.date.compareTo(a.date));
    await _store.save(updated);
    setState(() => _entries = updated);
    _clearForm();
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Mood saved')));
    }
  }

  Future<void> _deleteEntry(MoodEntry entry) async {
    final updated = List<MoodEntry>.from(_entries)
      ..removeWhere((e) => e.id == entry.id);
    await _store.save(updated);
    setState(() => _entries = updated);
    if (_editing?.id == entry.id) _clearForm();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Entry deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            final restored = List<MoodEntry>.from(_entries)..add(entry);
            restored.sort((a, b) => b.date.compareTo(a.date));
            await _store.save(restored);
            setState(() => _entries = restored);
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final average = weekAverage(_entries, today);
    final streak = currentStreak(_entries, today);
    final common = mostCommonLevel(_entries);
    final scores = lastSevenDayScores(_entries, today);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mood Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Start a fresh entry',
            onPressed: _clearForm,
          ),
        ],
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              children: [
                _buildTodayCard(),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildSummaryCard(
                      'This week',
                      average == 0 ? '—' : formatAverage(average),
                      'average mood',
                    ),
                    const SizedBox(width: 12),
                    _buildSummaryCard(
                      'Streak',
                      '$streak',
                      streak == 1 ? 'day in a row' : 'days in a row',
                    ),
                    const SizedBox(width: 12),
                    _buildSummaryCard(
                      'Most often',
                      common == 0 ? '—' : moodLabel(common),
                      'this month',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildChartCard(scores, today),
                const SizedBox(height: 16),
                const Text(
                  'History',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (_entries.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Nothing logged yet. Log your first mood above.',
                      ),
                    ),
                  )
                else
                  ..._entries.map(_buildHistoryTile),
              ],
            ),
    );
  }

  Widget _buildTodayCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _editing == null
                  ? 'How are you feeling today?'
                  : 'Editing ${formatShortDate(_editing!.date)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(5, (index) {
                final level = index + 1;
                final selected = _selectedLevel == level;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: InkWell(
                      onTap: () => setState(() => _selectedLevel = level),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: selected
                              ? _moodColours[index].withValues(alpha: 0.15)
                              : null,
                          border: Border.all(
                            color: selected
                                ? _moodColours[index]
                                : Colors.grey.shade300,
                            width: selected ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              _moodIcons[index],
                              color: _moodColours[index],
                              size: 30,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              moodLabels[index],
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: selected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'A short note (optional)',
                hintText: 'What made today feel like this?',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: moodTags.map((tag) {
                final selected = _selectedTags.contains(tag);
                return FilterChip(
                  label: Text(tag),
                  selected: selected,
                  onSelected: (value) {
                    setState(() {
                      if (value) {
                        _selectedTags.add(tag);
                      } else {
                        _selectedTags.remove(tag);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saveEntry,
                child: Text(
                  _editing == null ? "Save today's mood" : 'Update entry',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, String subtitle) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Text(
                title,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChartCard(List<double> scores, DateTime today) {
    final day = DateTime(today.year, today.month, today.day);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Last 7 days',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 132,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(7, (index) {
                  final score = scores[index];
                  final date = day.subtract(Duration(days: 6 - index));
                  final hasEntry = score > 0;
                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          hasEntry ? score.toStringAsFixed(0) : '',
                          style: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: hasEntry ? 16 + (score / 5) * 64 : 4,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: hasEntry
                                ? _moodColours[score.toInt() - 1]
                                : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          weekdays[date.weekday - 1],
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Bars show the mood score (1 to 5) for each day.',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryTile(MoodEntry entry) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _moodColours[entry.level - 1].withValues(
            alpha: 0.15,
          ),
          child: Icon(
            _moodIcons[entry.level - 1],
            color: _moodColours[entry.level - 1],
          ),
        ),
        title: Text(
          '${moodLabel(entry.level)} — ${formatShortDate(entry.date)}',
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (entry.note.isNotEmpty) Text(entry.note),
            if (entry.tags.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  entry.tags.join(' · '),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: 'Delete entry',
          onPressed: () => _deleteEntry(entry),
        ),
        onTap: () {
          _fillForm(entry);
          _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        },
      ),
    );
  }
}
