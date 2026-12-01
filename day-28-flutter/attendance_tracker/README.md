# Attendance Tracker

A simple Flutter app for keeping track of class attendance per subject. I
built it because most universities need at least 75% attendance, and it is
easy to lose count of how many classes you can still miss.

## What it does

- Six semester subjects to start with, each with its own colour
- Mark each class Present or Absent with one tap, and undo a mistaken tap
- Percentage bar per subject, red when it drops below 75%
- Tells you how many classes in a row to attend to get back to 75%, or how
  many you can still miss while staying above it
- Overall attendance ring at the top, with a count of subjects below 75%
- Add your own subjects, delete one (with undo), reset all counts
- Everything is saved on the device with shared_preferences

## How to run it

```bash
flutter pub get
flutter run
```

## What I practised

- Splitting an app into models, a storage class and screens
- Percentage maths: working out classes needed and classes that can be missed
- Saving a list of objects as JSON in shared_preferences
- Unit tests for the percentage logic, widget tests for marking attendance
