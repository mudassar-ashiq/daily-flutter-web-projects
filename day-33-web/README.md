# My Daily Journal

A daily journal in plain HTML, CSS and JavaScript. Write a short entry
for the day, pick how the day felt, and look back through old entries.
The page keeps a small summary: how many entries you have, your
day streak, how many entries this week, and how the days have felt
overall. Everything is saved in the browser, so it is still there when
you come back.

## What it does

- Write an entry with a title, a date, a mood and the entry itself
- Three starter entries so the page is not empty on the first visit
- One entry per day — saving over a date you already wrote about
  shows a message instead of making a duplicate
- Edit or delete an entry
- Filter by mood, search the titles and text, sort newest, oldest
  or longest first
- Summary boxes for total entries, current day streak, entries this
  week and total words written
- A mood breakdown showing how many days felt great, good, okay,
  low or rough
- Everything is saved in localStorage

## How to run it

Open `index.html` in a browser. Nothing to install, no build step.

## What I practised

- Keeping a list of objects in JavaScript and saving it with localStorage
- Rendering a list from data and re-rendering it after every change
- Working out a streak from a set of dates
- Counting words and adding up a total across the list
- One entry per day: checking for a clash before saving
- Handling clicks with one listener on the list instead of one per button
- Filtering, searching and sorting the same list in different ways
- Escaping user text before putting it into the page
