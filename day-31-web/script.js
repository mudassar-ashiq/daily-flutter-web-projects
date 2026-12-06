var STORAGE_KEY = 'reading-list-books-v1';

var starterBooks = [
  { id: 'b1', title: 'Clean Code', author: 'Robert C. Martin', totalPages: 464, pagesRead: 120, status: 'reading', addedAt: 5 },
  { id: 'b2', title: 'Atomic Habits', author: 'James Clear', totalPages: 320, pagesRead: 320, status: 'finished', addedAt: 4 },
  { id: 'b3', title: 'The Pragmatic Programmer', author: 'David Thomas and Andrew Hunt', totalPages: 352, pagesRead: 0, status: 'to-read', addedAt: 3 },
  { id: 'b4', title: 'Deep Work', author: 'Cal Newport', totalPages: 304, pagesRead: 45, status: 'reading', addedAt: 2 },
  { id: 'b5', title: 'Introduction to Algorithms', author: 'Thomas H. Cormen and others', totalPages: 1312, pagesRead: 0, status: 'to-read', addedAt: 1 }
];

var statusLabels = {
  'to-read': 'To read',
  'reading': 'Reading',
  'finished': 'Finished'
};

var books = loadBooks();
var currentFilter = 'all';
var currentSearch = '';
var currentSort = 'recent';

var bookList = document.getElementById('bookList');
var emptyMessage = document.getElementById('emptyMessage');
var addForm = document.getElementById('addForm');
var formError = document.getElementById('formError');

function loadBooks() {
  try {
    var saved = localStorage.getItem(STORAGE_KEY);
    if (saved) {
      var parsed = JSON.parse(saved);
      if (Array.isArray(parsed)) {
        return parsed;
      }
    }
  } catch (e) {
    // If the saved data is broken, fall back to the starter list.
  }
  return starterBooks.slice();
}

function saveBooks() {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(books));
  } catch (e) {
    // Storage can be full or blocked; the list still works for this visit.
  }
}

function escapeHtml(text) {
  return String(text)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

function progressPercent(book) {
  if (!book.totalPages) return 0;
  return Math.round((book.pagesRead / book.totalPages) * 100);
}

function visibleBooks() {
  var list = books.filter(function (book) {
    var matchesFilter = currentFilter === 'all' || book.status === currentFilter;
    var query = currentSearch.trim().toLowerCase();
    var matchesSearch = !query ||
      book.title.toLowerCase().indexOf(query) !== -1 ||
      book.author.toLowerCase().indexOf(query) !== -1;
    return matchesFilter && matchesSearch;
  });

  if (currentSort === 'title') {
    list.sort(function (a, b) { return a.title.localeCompare(b.title); });
  } else if (currentSort === 'progress') {
    list.sort(function (a, b) { return progressPercent(b) - progressPercent(a); });
  } else {
    list.sort(function (a, b) { return b.addedAt - a.addedAt; });
  }
  return list;
}

function renderStats() {
  var finished = books.filter(function (b) { return b.status === 'finished'; }).length;
  var reading = books.filter(function (b) { return b.status === 'reading'; }).length;
  var pages = books.reduce(function (sum, b) { return sum + b.pagesRead; }, 0);

  document.getElementById('statFinished').textContent = finished;
  document.getElementById('statReading').textContent = reading;
  document.getElementById('statPages').textContent = pages;
  document.getElementById('statTotal').textContent = books.length;
}

function bookCard(book) {
  var percent = progressPercent(book);
  var actionButton = '';
  if (book.status === 'to-read') {
    actionButton = '<button type="button" data-action="start" data-id="' + book.id + '">Start reading</button>';
  } else if (book.status === 'reading') {
    actionButton = '<button type="button" data-action="finish" data-id="' + book.id + '">Mark finished</button>';
  } else {
    actionButton = '<button type="button" data-action="again" data-id="' + book.id + '">Read again</button>';
  }

  return '<article class="book ' + book.status + '">' +
    '<div class="book-top">' +
      '<div><h3>' + escapeHtml(book.title) + '</h3>' +
      '<p class="book-author">' + escapeHtml(book.author) + '</p></div>' +
      '<span class="badge ' + book.status + '">' + statusLabels[book.status] + '</span>' +
    '</div>' +
    '<div class="progress"><div class="progress-fill" style="width: ' + percent + '%"></div></div>' +
    '<p class="pages">' + book.pagesRead + ' of ' + book.totalPages + ' pages &middot; ' + percent + '%</p>' +
    '<div class="book-actions">' +
      '<button type="button" data-action="minus" data-id="' + book.id + '">&minus; 10 pages</button>' +
      '<button type="button" data-action="plus" data-id="' + book.id + '">+ 10 pages</button>' +
      actionButton +
      '<button type="button" class="danger" data-action="delete" data-id="' + book.id + '">Delete</button>' +
    '</div>' +
  '</article>';
}

function renderList() {
  var list = visibleBooks();
  bookList.innerHTML = list.map(bookCard).join('');
  emptyMessage.hidden = list.length !== 0;
}

function render() {
  renderStats();
  renderList();
}

function findBook(id) {
  for (var i = 0; i < books.length; i++) {
    if (books[i].id === id) return books[i];
  }
  return null;
}

bookList.addEventListener('click', function (event) {
  var button = event.target.closest('button[data-action]');
  if (!button) return;
  var book = findBook(button.getAttribute('data-id'));
  if (!book) return;

  var action = button.getAttribute('data-action');
  if (action === 'plus') {
    book.pagesRead = Math.min(book.totalPages, book.pagesRead + 10);
    if (book.pagesRead === book.totalPages) book.status = 'finished';
  } else if (action === 'minus') {
    book.pagesRead = Math.max(0, book.pagesRead - 10);
    if (book.status === 'finished' && book.pagesRead < book.totalPages) {
      book.status = 'reading';
    }
  } else if (action === 'start') {
    book.status = 'reading';
  } else if (action === 'finish') {
    book.pagesRead = book.totalPages;
    book.status = 'finished';
  } else if (action === 'again') {
    book.pagesRead = 0;
    book.status = 'reading';
  } else if (action === 'delete') {
    if (!window.confirm('Remove "' + book.title + '" from your list?')) return;
    books = books.filter(function (b) { return b.id !== book.id; });
  }

  saveBooks();
  render();
});

addForm.addEventListener('submit', function (event) {
  event.preventDefault();
  var title = document.getElementById('titleInput').value.trim();
  var author = document.getElementById('authorInput').value.trim();
  var totalPages = parseInt(document.getElementById('pagesInput').value, 10);
  var status = document.getElementById('statusInput').value;

  if (!title || !author || !totalPages || totalPages < 1) {
    formError.textContent = 'Please fill in the title, author and a total page count of at least 1.';
    formError.hidden = false;
    return;
  }
  formError.hidden = true;

  books.unshift({
    id: 'b' + Date.now(),
    title: title,
    author: author,
    totalPages: totalPages,
    pagesRead: status === 'finished' ? totalPages : 0,
    status: status,
    addedAt: Date.now()
  });

  saveBooks();
  render();
  addForm.reset();
});

document.getElementById('filters').addEventListener('click', function (event) {
  var button = event.target.closest('.filter-btn');
  if (!button) return;
  currentFilter = button.getAttribute('data-filter');
  var buttons = document.querySelectorAll('.filter-btn');
  for (var i = 0; i < buttons.length; i++) {
    buttons[i].classList.toggle('active', buttons[i] === button);
  }
  renderList();
});

document.getElementById('searchInput').addEventListener('input', function (event) {
  currentSearch = event.target.value;
  renderList();
});

document.getElementById('sortSelect').addEventListener('change', function (event) {
  currentSort = event.target.value;
  renderList();
});

render();
