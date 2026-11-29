import 'package:flutter/material.dart';

import 'models.dart';
import 'sample_data.dart';
import 'task_store.dart';

void main() {
  runApp(const StudyPlannerApp());
}

class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Study Planner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const PlannerPage(),
    );
  }
}

enum TaskFilter { all, dueThisWeek, done }

class PlannerPage extends StatefulWidget {
  const PlannerPage({super.key});

  @override
  State<PlannerPage> createState() => _PlannerPageState();
}

class _PlannerPageState extends State<PlannerPage> {
  final _store = PlannerStore();
  List<Subject> _subjects = [];
  List<StudyTask> _tasks = [];
  bool _loading = true;
  TaskFilter _filter = TaskFilter.all;
  String? _subjectFilter;

  @override
  void initState() {
    super.initState();
    _loadPlanner();
  }

  Future<void> _loadPlanner() async {
    final loaded = await _store.load();
    var subjects = loaded.subjects;
    var tasks = loaded.tasks;
    if (subjects.isEmpty && tasks.isEmpty) {
      subjects = sampleSubjects();
      tasks = sampleTasks(DateTime.now());
      await _store.save(subjects, tasks);
    }
    if (!mounted) return;
    setState(() {
      _subjects = subjects;
      _tasks = tasks;
      _loading = false;
    });
  }

  Future<void> _save() => _store.save(_subjects, _tasks);

  Subject _subjectOf(StudyTask task) => _subjects.firstWhere(
    (s) => s.id == task.subjectId,
    orElse: () =>
        Subject(id: '', name: 'No subject', colorValue: Colors.grey.toARGB32()),
  );

  List<StudyTask> get _visibleTasks {
    var tasks = List<StudyTask>.of(_tasks);
    if (_subjectFilter != null) {
      tasks = tasks.where((t) => t.subjectId == _subjectFilter).toList();
    }
    final now = DateTime.now();
    switch (_filter) {
      case TaskFilter.dueThisWeek:
        tasks = tasks.where((t) => t.isDueThisWeek(now)).toList();
      case TaskFilter.done:
        tasks = tasks.where((t) => t.done).toList();
      case TaskFilter.all:
        break;
    }
    tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return tasks;
  }

  Future<void> _toggleDone(StudyTask task) async {
    setState(() => task.done = !task.done);
    await _save();
  }

  Future<void> _deleteTask(StudyTask task) async {
    final index = _tasks.indexOf(task);
    setState(() => _tasks.remove(task));
    await _save();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${task.title} deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            setState(() => _tasks.insert(index, task));
            await _save();
          },
        ),
      ),
    );
  }

  Future<void> _addTask() async {
    if (_subjects.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Add a subject first')));
      return;
    }
    final task = await showModalBottomSheet<StudyTask>(
      context: context,
      isScrollControlled: true,
      builder: (context) => AddTaskSheet(subjects: _subjects),
    );
    if (task == null) return;
    setState(() => _tasks.add(task));
    await _save();
  }

  Future<void> _addSubject() async {
    final nameController = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New subject'),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Subject name',
            hintText: 'e.g. Parallel Computing',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(context).pop(nameController.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    const palette = [
      Colors.indigo,
      Colors.teal,
      Colors.deepOrange,
      Colors.brown,
      Colors.green,
      Colors.purple,
    ];
    final color = palette[_subjects.length % palette.length];
    setState(() {
      _subjects.add(
        Subject(id: newId(), name: name, colorValue: color.toARGB32()),
      );
    });
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final overdue = _tasks.where((t) => t.isOverdue(now)).length;
    final dueThisWeek = _tasks.where((t) => t.isDueThisWeek(now)).length;
    final doneCount = _tasks.where((t) => t.done).length;
    final visible = _visibleTasks;

    return Scaffold(
      appBar: AppBar(title: const Text('Study planner')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _SummaryStat(
                            label: 'Due this week',
                            value: '$dueThisWeek',
                          ),
                          _SummaryStat(label: 'Overdue', value: '$overdue'),
                          _SummaryStat(
                            label: 'Done',
                            value: '$doneCount of ${_tasks.length}',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 124,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    itemCount: _subjects.length + 1,
                    itemBuilder: (context, index) {
                      if (index == _subjects.length) {
                        return _AddSubjectCard(onTap: _addSubject);
                      }
                      final subject = _subjects[index];
                      final progress = subjectProgress(subject.id, _tasks);
                      final count = _tasks
                          .where((t) => t.subjectId == subject.id)
                          .length;
                      final selected = _subjectFilter == subject.id;
                      return _SubjectCard(
                        subject: subject,
                        taskCount: count,
                        progress: progress,
                        selected: selected,
                        onTap: () => setState(() {
                          _subjectFilter = selected ? null : subject.id;
                        }),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      FilterChip(
                        label: const Text('All'),
                        selected: _filter == TaskFilter.all,
                        onSelected: (_) =>
                            setState(() => _filter = TaskFilter.all),
                      ),
                      FilterChip(
                        label: const Text('Due this week'),
                        selected: _filter == TaskFilter.dueThisWeek,
                        onSelected: (_) =>
                            setState(() => _filter = TaskFilter.dueThisWeek),
                      ),
                      FilterChip(
                        label: const Text('Done'),
                        selected: _filter == TaskFilter.done,
                        onSelected: (_) =>
                            setState(() => _filter = TaskFilter.done),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: visible.isEmpty
                      ? const Center(
                          child: Text('Nothing here yet. Tap + to add a task.'),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                          itemCount: visible.length,
                          itemBuilder: (context, index) {
                            final task = visible[index];
                            final subject = _subjectOf(task);
                            final overdueTask = task.isOverdue(now);
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                leading: Checkbox(
                                  value: task.done,
                                  onChanged: (_) => _toggleDone(task),
                                ),
                                title: Text(
                                  task.title,
                                  style: task.done
                                      ? const TextStyle(
                                          decoration:
                                              TextDecoration.lineThrough,
                                        )
                                      : null,
                                ),
                                subtitle: Text(
                                  '${subject.name}  •  ${formatDate(task.dueDate)}'
                                  '\n${dueLabel(task.dueDate, now: now)}',
                                  style: overdueTask
                                      ? TextStyle(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .error,
                                        )
                                      : null,
                                ),
                                isThreeLine: true,
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => _deleteTask(task),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTask,
        tooltip: 'New task',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 2),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _SubjectCard extends StatelessWidget {
  const _SubjectCard({
    required this.subject,
    required this.taskCount,
    required this.progress,
    required this.selected,
    required this.onTap,
  });

  final Subject subject;
  final int taskCount;
  final double progress;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        color: selected ? subject.color.withValues(alpha: 0.15) : null,
        child: Container(
          width: 168,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: subject.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      subject.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '$taskCount ${taskCount == 1 ? 'task' : 'tasks'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: progress),
              const SizedBox(height: 4),
              Text(
                '${(progress * 100).round()}% done',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddSubjectCard extends StatelessWidget {
  const _AddSubjectCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Container(
          width: 132,
          padding: const EdgeInsets.all(12),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add),
              SizedBox(height: 6),
              Text('Add subject', maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}

class AddTaskSheet extends StatefulWidget {
  const AddTaskSheet({super.key, required this.subjects});

  final List<Subject> subjects;

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  final _titleController = TextEditingController();
  late String _subjectId;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 1));

  @override
  void initState() {
    super.initState();
    _subjectId = widget.subjects.first.id;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('New task', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Task',
              hintText: 'e.g. Revise chapter 4',
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _subjectId,
            decoration: const InputDecoration(labelText: 'Subject'),
            items: widget.subjects
                .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _subjectId = value);
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text('Due: ${formatDate(_dueDate)}'),
              const Spacer(),
              TextButton(
                onPressed: _pickDate,
                child: const Text('Change date'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                final title = _titleController.text.trim();
                if (title.isEmpty) return;
                Navigator.of(context).pop(
                  StudyTask(
                    id: newId(),
                    title: title,
                    subjectId: _subjectId,
                    dueDate: _dueDate,
                  ),
                );
              },
              child: const Text('Add task'),
            ),
          ),
        ],
      ),
    );
  }
}
