// Task board: three columns, drag and drop, saved in localStorage.

var STORAGE_KEY = "task-board-tasks-v1";
var COLUMNS = ["todo", "doing", "done"];
var COLUMN_LABELS = { todo: "To do", doing: "Doing", done: "Done" };

var starterTasks = [
  { id: "t1", title: "Revise OS chapter 5 — memory management", priority: "high", due: "2026-12-01", column: "todo" },
  { id: "t2", title: "Finish SCaD lab assignment", priority: "high", due: "2026-12-02", column: "doing" },
  { id: "t3", title: "Prepare slides for TaBW presentation", priority: "medium", due: "2026-12-04", column: "todo" },
  { id: "t4", title: "MAD quiz revision — widgets and state", priority: "medium", due: "", column: "todo" },
  { id: "t5", title: "Submit OS Assignment 4", priority: "high", due: "2026-11-27", column: "done" },
  { id: "t6", title: "Read P&DC notes on distributed systems", priority: "low", due: "", column: "doing" }
];

var tasks = loadTasks();
var filter = "all";
var draggedId = null;

var boardEl = document.getElementById("board");
var formEl = document.getElementById("add-form");
var titleInput = document.getElementById("title-input");
var priorityInput = document.getElementById("priority-input");
var dueInput = document.getElementById("due-input");
var errorEl = document.getElementById("form-error");
var filterSelect = document.getElementById("filter-select");
var totalCountEl = document.getElementById("total-count");

function loadTasks() {
  try {
    var saved = JSON.parse(localStorage.getItem(STORAGE_KEY));
    if (Array.isArray(saved)) {
      return saved.filter(function (t) {
        return t && typeof t.title === "string" && COLUMNS.indexOf(t.column) !== -1;
      });
    }
  } catch (e) {
    // Corrupt saved data: fall back to the starter tasks.
  }
  return starterTasks.slice();
}

function saveTasks() {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(tasks));
}

function newId() {
  return "t" + Date.now().toString(36) + Math.floor(Math.random() * 1000);
}

function formatDue(due) {
  if (!due) return "No due date";
  var parts = due.split("-");
  var months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun",
                "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
  return parseInt(parts[2], 10) + " " + months[parseInt(parts[1], 10) - 1];
}

function isOverdue(task) {
  if (!task.due || task.column === "done") return false;
  var today = new Date();
  today.setHours(0, 0, 0, 0);
  var dueDate = new Date(task.due + "T00:00:00");
  return dueDate < today;
}

function visibleTasks() {
  if (filter === "all") return tasks;
  return tasks.filter(function (t) { return t.priority === filter; });
}

function render() {
  var visible = visibleTasks();

  COLUMNS.forEach(function (column) {
    var listEl = document.getElementById("list-" + column);
    var countEl = document.getElementById("count-" + column);
    listEl.innerHTML = "";

    var inColumn = visible.filter(function (t) { return t.column === column; });
    var totalInColumn = tasks.filter(function (t) { return t.column === column; }).length;
    countEl.textContent = totalInColumn;

    if (inColumn.length === 0) {
      var empty = document.createElement("li");
      empty.className = "empty";
      empty.textContent = totalInColumn === 0
        ? "No tasks here yet."
        : "No tasks with this priority.";
      listEl.appendChild(empty);
      return;
    }

    inColumn.forEach(function (task) {
      listEl.appendChild(buildTaskCard(task));
    });
  });

  totalCountEl.textContent = tasks.length + (tasks.length === 1 ? " task" : " tasks") + " in total";
}

function buildTaskCard(task) {
  var li = document.createElement("li");
  li.className = "task";
  li.draggable = true;
  li.dataset.id = task.id;

  var title = document.createElement("span");
  title.className = "task-title";
  title.textContent = task.title;
  li.appendChild(title);

  var meta = document.createElement("div");
  meta.className = "task-meta";

  var badge = document.createElement("span");
  badge.className = "priority priority-" + task.priority;
  badge.textContent = task.priority.charAt(0).toUpperCase() + task.priority.slice(1);
  meta.appendChild(badge);

  var due = document.createElement("span");
  due.textContent = formatDue(task.due);
  if (isOverdue(task)) {
    due.className = "due-overdue";
    due.textContent += " — overdue";
  }
  meta.appendChild(due);
  li.appendChild(meta);

  var actions = document.createElement("div");
  actions.className = "task-actions";

  var moveSelect = document.createElement("select");
  moveSelect.setAttribute("aria-label", "Move task to");
  var placeholder = document.createElement("option");
  placeholder.value = "";
  placeholder.textContent = "Move to…";
  moveSelect.appendChild(placeholder);
  COLUMNS.forEach(function (column) {
    if (column === task.column) return;
    var option = document.createElement("option");
    option.value = column;
    option.textContent = COLUMN_LABELS[column];
    moveSelect.appendChild(option);
  });
  moveSelect.addEventListener("change", function () {
    if (!moveSelect.value) return;
    moveTask(task.id, moveSelect.value);
  });
  actions.appendChild(moveSelect);

  var deleteBtn = document.createElement("button");
  deleteBtn.className = "delete-btn";
  deleteBtn.type = "button";
  deleteBtn.textContent = "Delete";
  deleteBtn.addEventListener("click", function () {
    tasks = tasks.filter(function (t) { return t.id !== task.id; });
    saveTasks();
    render();
  });
  actions.appendChild(deleteBtn);

  li.appendChild(actions);

  li.addEventListener("dragstart", function (event) {
    draggedId = task.id;
    li.classList.add("dragging");
    event.dataTransfer.setData("text/plain", task.id);
    event.dataTransfer.effectAllowed = "move";
  });

  li.addEventListener("dragend", function () {
    draggedId = null;
    li.classList.remove("dragging");
    document.querySelectorAll(".column.drag-over").forEach(function (col) {
      col.classList.remove("drag-over");
    });
  });

  return li;
}

function moveTask(id, column) {
  var task = tasks.find(function (t) { return t.id === id; });
  if (!task || task.column === column) return;
  task.column = column;
  saveTasks();
  render();
}

document.querySelectorAll(".column").forEach(function (columnEl) {
  columnEl.addEventListener("dragover", function (event) {
    event.preventDefault();
    event.dataTransfer.dropEffect = "move";
    columnEl.classList.add("drag-over");
  });

  columnEl.addEventListener("dragleave", function () {
    columnEl.classList.remove("drag-over");
  });

  columnEl.addEventListener("drop", function (event) {
    event.preventDefault();
    columnEl.classList.remove("drag-over");
    var id = event.dataTransfer.getData("text/plain") || draggedId;
    if (id) moveTask(id, columnEl.dataset.column);
  });
});

formEl.addEventListener("submit", function (event) {
  event.preventDefault();
  var title = titleInput.value.trim();
  if (!title) {
    errorEl.textContent = "Write the task first.";
    errorEl.hidden = false;
    titleInput.focus();
    return;
  }
  errorEl.hidden = true;
  tasks.unshift({
    id: newId(),
    title: title,
    priority: priorityInput.value,
    due: dueInput.value,
    column: "todo"
  });
  saveTasks();
  render();
  formEl.reset();
  priorityInput.value = "medium";
  titleInput.focus();
});

filterSelect.addEventListener("change", function () {
  filter = filterSelect.value;
  render();
});

document.getElementById("clear-done-btn").addEventListener("click", function () {
  if (!tasks.some(function (t) { return t.column === "done"; })) return;
  if (!window.confirm("Delete all tasks in the Done column?")) return;
  tasks = tasks.filter(function (t) { return t.column !== "done"; });
  saveTasks();
  render();
});

render();
