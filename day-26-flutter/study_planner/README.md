# Study Planner

A simple Flutter app for keeping study tasks organised by subject. I built
it to keep track of assignments, revisions and deadlines across my semester
subjects without juggling paper lists.

## What it does

- Add subjects, each with its own colour and a progress bar
- Add tasks with a subject and a due date
- See at a glance how many tasks are due this week, overdue, or done
- Tap a subject card to see only that subject's tasks
- Filter the list: all, due this week, or done
- Tick tasks off, delete them (with undo), and everything is saved on the
  device with shared_preferences

## How to run it

```bash
flutter pub get
flutter run
```

## What I practised

- Splitting an app into models, a storage class and screens
- Working with dates: overdue checks, "due in N days" labels, date picker
- Saving a list of objects as JSON in shared_preferences
- Unit tests for the date and progress logic, widget tests for the main screen
