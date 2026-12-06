const STORAGE_KEY = 'dailyJournalEntries';

const MOODS = ['great', 'good', 'okay', 'low', 'rough'];

const form = document.getElementById('entryForm');
const formHeading = document.getElementById('formHeading');
const editIdInput = document.getElementById('editId');
const titleInput = document.getElementById('titleInput');
const dateInput = document.getElementById('dateInput');
const textInput = document.getElementById('textInput');
const saveBtn = document.getElementById('saveBtn');
const cancelEditBtn = document.getElementById('cancelEditBtn');
const formError = document.getElementById('formError');
const entryList = document.getElementById('entryList');
const emptyMessage = document.getElementById('emptyMessage');
const searchInput = document.getElementById('searchInput');
const sortSelect = document.getElementById('sortSelect');
const filtersBox = document.getElementById('filters');

let entries = loadEntries();
let activeFilter = 'all';

function loadEntries() {
  try {
    const saved = JSON.parse(localStorage.getItem(STORAGE_KEY));
    if (Array.isArray(saved) && saved.length > 0) return saved;
  } catch (e) {
    // corrupted save, fall through to starter entries
  }
  const seeded = starterEntries();
  saveEntries(seeded);
  return seeded;
}

function saveEntries(list) {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(list));
}

function daysAgo(n) {
  const d = new Date();
  d.setDate(d.getDate() - n);
  return d.toISOString().slice(0, 10);
}

function starterEntries() {
  return [
    {
      id: 'seed-1',
      title: 'A slow Sunday',
      date: daysAgo(2),
      mood: 'good',
      text: 'Stayed in most of the day and finally finished the book I started last month. Made tea in the afternoon and watched the rain for a while. Nothing big happened, and that was fine.'
    },
    {
      id: 'seed-2',
      title: 'Long lab day',
      date: daysAgo(1),
      mood: 'okay',
      text: 'Lab ran late and the last hour dragged on. The group work went better than expected though — we got the main part working before leaving. Tired now, but at least it is done.'
    },
    {
      id: 'seed-3',
      title: 'First entry',
      date: daysAgo(0),
      mood: 'great',
      text: 'Starting this journal today. The idea is simple: a few honest lines every evening, so the small days do not all blur together. Let us see how long the streak lasts.'
    }
  ];
}

function wordCount(text) {
  const words = text.trim().split(/\s+/).filter(Boolean);
  return words.length;
}

function escapeHtml(value) {
  return value
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

function formatDate(isoDate) {
  const date = new Date(isoDate + 'T00:00:00');
  return date.toLocaleDateString('en-GB', {
    weekday: 'long',
    day: 'numeric',
    month: 'long',
    year: 'numeric'
  });
}

function showError(message) {
  formError.textContent = message;
  formError.hidden = !message;
}

function currentStreak() {
  const dates = new Set(entries.map((e) => e.date));
  let streak = 0;
  const day = new Date();
  // a streak can start from yesterday if today has no entry yet
  if (!dates.has(day.toISOString().slice(0, 10))) {
    day.setDate(day.getDate() - 1);
  }
  while (dates.has(day.toISOString().slice(0, 10))) {
    streak += 1;
    day.setDate(day.getDate() - 1);
  }
  return streak;
}

function renderStats() {
  document.getElementById('statTotal').textContent = entries.length;
  document.getElementById('statStreak').textContent = currentStreak();

  const weekStart = new Date();
  weekStart.setDate(weekStart.getDate() - 6);
  const weekStartIso = weekStart.toISOString().slice(0, 10);
  document.getElementById('statWeek').textContent =
    entries.filter((e) => e.date >= weekStartIso).length;

  document.getElementById('statWords').textContent =
    entries.reduce((total, e) => total + wordCount(e.text), 0);
}

function renderMoodBars() {
  const box = document.getElementById('moodBars');
  const counts = {};
  MOODS.forEach((m) => { counts[m] = 0; });
  entries.forEach((e) => { counts[e.mood] = (counts[e.mood] || 0) + 1; });
  const max = Math.max(1, ...Object.values(counts));

  box.innerHTML = MOODS.map((mood) => {
    const count = counts[mood];
    const width = Math.round((count / max) * 100);
    const label = mood.charAt(0).toUpperCase() + mood.slice(1);
    return '<div class="mood-row">' +
      '<span class="mood-name">' + label + '</span>' +
      '<div class="mood-track"><div class="mood-fill" style="width:' + width + '%"></div></div>' +
      '<span class="mood-count">' + count + '</span>' +
      '</div>';
  }).join('');
}

function visibleEntries() {
  const query = searchInput.value.trim().toLowerCase();
  let list = entries.filter((e) => {
    const moodOk = activeFilter === 'all' || e.mood === activeFilter;
    const queryOk = !query ||
      e.title.toLowerCase().includes(query) ||
      e.text.toLowerCase().includes(query);
    return moodOk && queryOk;
  });

  if (sortSelect.value === 'oldest') {
    list = [...list].sort((a, b) => a.date.localeCompare(b.date));
  } else if (sortSelect.value === 'longest') {
    list = [...list].sort((a, b) => wordCount(b.text) - wordCount(a.text));
  } else {
    list = [...list].sort((a, b) => b.date.localeCompare(a.date));
  }
  return list;
}

function renderEntries() {
  const list = visibleEntries();
  emptyMessage.hidden = list.length > 0;

  entryList.innerHTML = list.map((entry) => {
    const moodLabel = entry.mood.charAt(0).toUpperCase() + entry.mood.slice(1);
    return '<article class="entry">' +
      '<div class="entry-head">' +
        '<h3 class="entry-title">' + escapeHtml(entry.title) + '</h3>' +
        '<span class="entry-date">' + formatDate(entry.date) + '</span>' +
      '</div>' +
      '<div class="entry-meta">' +
        '<span class="mood-tag ' + entry.mood + '">' + moodLabel + '</span>' +
        '<span class="word-count">' + wordCount(entry.text) + ' words</span>' +
      '</div>' +
      '<p class="entry-text">' + escapeHtml(entry.text) + '</p>' +
      '<div class="entry-actions">' +
        '<button type="button" class="link-btn" data-edit="' + entry.id + '">Edit</button>' +
        '<button type="button" class="link-btn delete" data-delete="' + entry.id + '">Delete</button>' +
      '</div>' +
      '</article>';
  }).join('');
}

function render() {
  renderStats();
  renderMoodBars();
  renderEntries();
}

function resetForm() {
  form.reset();
  editIdInput.value = '';
  formHeading.textContent = "Write today's entry";
  saveBtn.textContent = 'Save entry';
  cancelEditBtn.hidden = true;
  dateInput.value = new Date().toISOString().slice(0, 10);
  showError('');
}

form.addEventListener('submit', (event) => {
  event.preventDefault();

  const title = titleInput.value.trim();
  const date = dateInput.value;
  const mood = form.querySelector('input[name="mood"]:checked').value;
  const text = textInput.value.trim();

  if (!title || !text || !date) {
    showError('Please fill in the title, date and entry before saving.');
    return;
  }

  const editingId = editIdInput.value;
  const clash = entries.find((e) => e.date === date && e.id !== editingId);
  if (clash) {
    showError('You already have an entry for ' + formatDate(date) + '. Edit that one instead.');
    return;
  }

  if (editingId) {
    const entry = entries.find((e) => e.id === editingId);
    entry.title = title;
    entry.date = date;
    entry.mood = mood;
    entry.text = text;
  } else {
    entries.push({
      id: 'entry-' + Date.now(),
      title: title,
      date: date,
      mood: mood,
      text: text
    });
  }

  saveEntries(entries);
  resetForm();
  render();
});

cancelEditBtn.addEventListener('click', resetForm);

entryList.addEventListener('click', (event) => {
  const editBtn = event.target.closest('[data-edit]');
  const deleteBtn = event.target.closest('[data-delete]');

  if (editBtn) {
    const entry = entries.find((e) => e.id === editBtn.dataset.edit);
    if (!entry) return;
    editIdInput.value = entry.id;
    titleInput.value = entry.title;
    dateInput.value = entry.date;
    textInput.value = entry.text;
    form.querySelector('input[name="mood"][value="' + entry.mood + '"]').checked = true;
    formHeading.textContent = 'Edit entry';
    saveBtn.textContent = 'Save changes';
    cancelEditBtn.hidden = false;
    showError('');
    form.scrollIntoView({ behavior: 'smooth' });
  }

  if (deleteBtn) {
    const entry = entries.find((e) => e.id === deleteBtn.dataset.delete);
    if (!entry) return;
    if (!confirm('Delete the entry "' + entry.title + '"? This cannot be undone.')) return;
    entries = entries.filter((e) => e.id !== entry.id);
    saveEntries(entries);
    render();
  }
});

filtersBox.addEventListener('click', (event) => {
  const btn = event.target.closest('.filter-btn');
  if (!btn) return;
  activeFilter = btn.dataset.filter;
  filtersBox.querySelectorAll('.filter-btn').forEach((b) => {
    b.classList.toggle('active', b === btn);
  });
  renderEntries();
});

searchInput.addEventListener('input', renderEntries);
sortSelect.addEventListener('change', renderEntries);

dateInput.value = new Date().toISOString().slice(0, 10);
render();
