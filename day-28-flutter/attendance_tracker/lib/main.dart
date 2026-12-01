import 'package:flutter/material.dart';

import 'attendance_store.dart';
import 'models.dart';
import 'sample_data.dart';

void main() {
  runApp(const AttendanceApp());
}

class AttendanceApp extends StatelessWidget {
  const AttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Attendance Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D6F),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const AttendanceHomePage(),
    );
  }
}

class AttendanceHomePage extends StatefulWidget {
  const AttendanceHomePage({super.key});

  @override
  State<AttendanceHomePage> createState() => _AttendanceHomePageState();
}

class _AttendanceHomePageState extends State<AttendanceHomePage> {
  final _store = AttendanceStore();
  List<Subject> _subjects = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var subjects = await _store.load();
    if (subjects.isEmpty) {
      subjects = sampleSubjects();
      await _store.save(subjects);
    }
    setState(() {
      _subjects = subjects;
      _loading = false;
    });
  }

  Future<void> _save() => _store.save(_subjects);

  void _mark(Subject subject, bool present) {
    setState(() {
      subject.classesHeld++;
      if (present) subject.classesAttended++;
    });
    _save();
  }

  void _undoMark(Subject subject, bool present) {
    if (subject.classesHeld == 0) return;
    setState(() {
      subject.classesHeld--;
      if (present && subject.classesAttended > 0) {
        subject.classesAttended--;
      }
    });
    _save();
  }

  void _removeSubject(Subject subject) {
    setState(() {
      _subjects.remove(subject);
    });
    _save();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${subject.name} removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() => _subjects.add(subject));
            _save();
          },
        ),
      ),
    );
  }

  Future<void> _showAddSubjectDialog() async {
    final nameController = TextEditingController();
    var pickedColor = 0xFF2E7D6F;
    const colors = [
      0xFF2E7D6F,
      0xFF3E5C9A,
      0xFF7A4FA3,
      0xFFB05A2A,
      0xFF8A6D1B,
      0xFF4A7A3A,
    ];

    final added = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add a subject'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Subject name',
                      hintText: 'e.g. Database Systems',
                    ),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: colors.map((value) {
                      return GestureDetector(
                        onTap: () => setDialogState(() => pickedColor = value),
                        child: CircleAvatar(
                          backgroundColor: Color(value),
                          radius: pickedColor == value ? 18 : 14,
                          child: pickedColor == value
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 18,
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );

    if (added == true && nameController.text.trim().isNotEmpty) {
      setState(() {
        _subjects.add(
          Subject(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            name: nameController.text.trim(),
            colorValue: pickedColor,
          ),
        );
      });
      _save();
    }
  }

  @override
  Widget build(BuildContext context) {
    final overall = overallPercentage(_subjects);
    final belowCount = _subjects.where((s) => s.isBelowRequired).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset all counts',
            onPressed: _subjects.isEmpty
                ? null
                : () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Reset all counts?'),
                        content: const Text(
                          'This sets every subject back to zero '
                          'classes held and attended.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      setState(() {
                        for (final s in _subjects) {
                          s.classesHeld = 0;
                          s.classesAttended = 0;
                        }
                      });
                      _save();
                    }
                  },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _subjects.isEmpty
          ? const Center(child: Text('No subjects yet. Tap + to add one.'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
              children: [
                _OverallCard(
                  overall: overall,
                  belowCount: belowCount,
                  total: _subjects.length,
                ),
                const SizedBox(height: 12),
                ..._subjects.map(
                  (subject) => _SubjectCard(
                    subject: subject,
                    onPresent: () => _mark(subject, true),
                    onAbsent: () => _mark(subject, false),
                    onUndo: () => _undoMark(subject, true),
                    onDelete: () => _removeSubject(subject),
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddSubjectDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add subject'),
      ),
    );
  }
}

class _OverallCard extends StatelessWidget {
  const _OverallCard({
    required this.overall,
    required this.belowCount,
    required this.total,
  });

  final double overall;
  final int belowCount;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onTrack = belowCount == 0;
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            SizedBox(
              width: 72,
              height: 72,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: overall / 100,
                      strokeWidth: 7,
                      backgroundColor: theme.colorScheme.surface,
                    ),
                  ),
                  Text(
                    '${overall.toStringAsFixed(0)}%',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Overall attendance',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    onTrack
                        ? 'All $total subjects are at or above 75%.'
                        : '$belowCount of $total subjects below 75% — '
                              'attend the next few classes.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubjectCard extends StatelessWidget {
  const _SubjectCard({
    required this.subject,
    required this.onPresent,
    required this.onAbsent,
    required this.onUndo,
    required this.onDelete,
  });

  final Subject subject;
  final VoidCallback onPresent;
  final VoidCallback onAbsent;
  final VoidCallback onUndo;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = subject.percentage;
    final barColor = subject.isBelowRequired
        ? theme.colorScheme.error
        : subject.color;
    final hint = subject.classesHeld == 0
        ? 'No classes marked yet.'
        : subject.isBelowRequired
        ? 'Attend the next ${subject.classesNeededToReachTarget()} '
              'class(es) to reach ${subject.requiredPercent}%.'
        : 'You can miss ${subject.classesCanStillMiss()} more '
              'class(es) and stay above ${subject.requiredPercent}%.';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(backgroundColor: subject.color, radius: 6),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    subject.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${pct.toStringAsFixed(1)}%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: barColor,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Delete subject',
                  onPressed: onDelete,
                ),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: pct / 100,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              color: barColor,
            ),
            const SizedBox(height: 8),
            Text(
              '${subject.classesAttended} of ${subject.classesHeld} '
              'classes attended',
              style: theme.textTheme.bodyMedium,
            ),
            Text(
              hint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: subject.isBelowRequired
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onPresent,
                    icon: const Icon(Icons.check),
                    label: const Text('Present'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onAbsent,
                    icon: const Icon(Icons.close),
                    label: const Text('Absent'),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: subject.classesHeld > 0 ? onUndo : null,
                  icon: const Icon(Icons.undo),
                  tooltip: 'Undo last mark',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
