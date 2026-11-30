# Task Board

A Kanban-style task board in plain HTML, CSS and JavaScript. Three columns —
To do, Doing and Done. Drag a task card from one column to another, or move
it from the menu on the card. Add tasks with a priority and a due date,
filter the board by priority, and clear finished tasks in one go. Overdue
tasks are marked in red. Everything is saved in localStorage, so the board
is still there after the page is closed.

## What it does

- Three columns: To do, Doing and Done, with a count on each one
- Drag and drop tasks between columns, with a "Move to" menu on each card
  for touch screens
- Add tasks with a title, priority (low, medium, high) and an optional
  due date
- Overdue tasks are highlighted, unless they are already done
- Filter the board by priority, and clear all done tasks at once
- Tasks are saved in localStorage

## How to run it

Open `index.html` in a browser. Nothing to install, no build step.

## What I practised

- HTML5 drag and drop: dragstart, dragover and drop events
- Keeping the board state in one array and re-rendering it from state
- Saving and loading state with localStorage, with a fallback if the
  saved data is broken
- Building the task cards with DOM methods instead of innerHTML strings
- Date handling for overdue tasks, and a small responsive layout with
  one breakpoint
