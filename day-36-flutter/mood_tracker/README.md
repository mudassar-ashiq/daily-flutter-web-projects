# Mood Tracker

A simple Flutter app for logging how I feel each day. I made it
because I wanted a quick way to notice patterns in my mood — like
whether bad sleep or heavy study days line up with low days — without
a big journaling app.

## What it does

- Six sample days to start with, so the screens are not empty
- Log one mood a day (Bad to Great) with a short note and tags like
  Study, Sleep or Friends
- Tap a past entry to edit it, delete one with undo if you tap it
  by mistake
- Week average mood, a streak count for days logged in a row, and
  the mood logged most often
- A bar chart of the last seven days
- History list with the note and tags for each day
- Everything is saved on the device with shared_preferences

## How to run it

```bash
flutter pub get
flutter run
```

## What I practised

- A model class with toJson/fromJson and copyWith
- Working out a week average, a logging streak and a 7-day window
  from a list of dated entries
- A small bar chart built from plain containers
- Filter chips for tags and a form that also works for editing
- Unit tests for the average, streak and formatting, widget tests
  for the home screen and saving a mood
