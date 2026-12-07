# Water Tracker

A simple Flutter app for keeping track of how much water I drink
in a day. I built it because I kept forgetting to drink enough
water during long study sessions, and I wanted a quick way to log
a glass without opening a big health app.

## What it does

- Seven sample days to start with, so the screens are not empty
- A progress ring showing how much of the daily goal is done
- Quick-add buttons for a glass (250 ml) and a bottle (500 ml),
  plus a custom amount
- Daily goal can be changed (default 2 L)
- A streak count for days in a row the goal was met
- A bar chart of the last seven days, goal days shown in solid blue
- Today's drinks listed with the time, delete one with undo if you
  tap it by mistake
- Everything is saved on the device with shared_preferences

## How to run it

```bash
flutter pub get
flutter run
```

## What I practised

- A model class with toJson/fromJson and copyWith
- Working out daily totals, streaks and a 7-day window from a list
  of timestamped entries
- A progress ring built on CircularProgressIndicator
- A small bar chart built from plain containers
- Dialogs for the custom amount and the daily goal
- Unit tests for the totals, streak and formatting, widget tests
  for the home screen and the quick-add buttons
