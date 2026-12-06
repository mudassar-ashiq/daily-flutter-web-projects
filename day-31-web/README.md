# My Reading List

A reading tracker in plain HTML, CSS and JavaScript. Add the books you
want to read, update your page count as you go, and see your progress at
a glance. The list is saved in the browser, so it is still there when
you come back.

## What it does

- Add books with a title, author, total pages and a starting status
- Five starter books so the page is not empty on the first visit
- Update progress in steps of 10 pages; reaching the last page marks the
  book finished
- Start reading, mark finished, read again, or delete a book
- Filter by status (to read, reading, finished), search by title or
  author, and sort by recent, title or most progress
- Summary boxes for books finished, books reading, total pages read and
  books on the list
- Everything is saved in localStorage

## How to run it

Open `index.html` in a browser. Nothing to install, no build step.

## What I practised

- Keeping a list of objects in JavaScript and saving it with localStorage
- Rendering a list from data and re-rendering it after every change
- Handling clicks with one listener on the list instead of one per button
- Filtering, searching and sorting the same list in different ways
- Working out a percentage and drawing it as a progress bar
- Basic form validation before adding a new book
