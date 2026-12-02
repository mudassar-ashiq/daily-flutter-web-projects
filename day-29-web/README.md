# Typing Speed Test

A typing speed test in plain HTML, CSS and JavaScript. A passage is shown
on the page and you type it in the box below. Each letter turns green when
it is right and red when it is wrong, and your words per minute and accuracy
are updated live while you type. When the time runs out, or you finish the
passage, you get a final result with correct and wrong character counts.

## What it does

- Three difficulties: easy (short common words), medium (longer words),
  hard (words with capitals and punctuation)
- Time choices of 30 seconds, 60 seconds or 2 minutes; the timer starts
  on the first keystroke
- Live words per minute, accuracy and passage progress
- Per-character highlighting so you can see mistakes as you make them
- Best speed and the last five results saved in localStorage
- Pasting is blocked, so the result is always typed by hand

## How to run it

Open `index.html` in a browser. Nothing to install, no build step.

## What I practised

- Comparing typed input with a target string character by character
- Building the passage from spans and updating their classes as you type
- A countdown with setInterval, started on the first input event
- Working out WPM as (correct characters / 5) / minutes typed
- Saving and loading the best score and recent results with localStorage
- Picking random words without repeating them in the same passage
