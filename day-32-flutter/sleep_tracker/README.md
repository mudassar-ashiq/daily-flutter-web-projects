# Sleep Tracker

A simple Flutter app for logging how I sleep: bedtime, wake time, how
rested I felt, and a short note. I built it because my sleep has been all
over the place with late-night assignments, and I wanted to see the pattern
instead of guessing.

## What it does

- Seven sample nights to start with, so the screen is not empty
- Log a night with a date, bedtime, wake time, a 1–5 rest rating and a note
- Average sleep for the week with a progress bar against an 8-hour goal
- A bar chart of the last seven nights, short nights shown in orange
- Tap a night to edit it, delete one with undo if you tap it by mistake
- Everything is saved on the device with shared_preferences

## How to run it

```bash
flutter pub get
flutter run
```

## What I practised

- A model class with toJson/fromJson and copyWith
- Duration maths across midnight (bedtime before, wake time after)
- A small custom bar chart built from plain containers
- Date and time pickers in a bottom sheet
- Saving a list of objects as JSON in shared_preferences
- Unit tests for the duration maths and averages, widget tests for the
  list, the summary and the add form
