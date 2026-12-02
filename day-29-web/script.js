// Word lists for each difficulty. Easy words are short and common,
// medium words are longer, hard words add capitals and punctuation.
var WORDS = {
  easy: [
    "time", "day", "way", "man", "new", "old", "big", "small", "good", "bad",
    "work", "home", "book", "read", "play", "run", "walk", "talk", "look", "see",
    "food", "water", "tree", "road", "town", "shop", "room", "door", "wall", "fire",
    "sun", "rain", "wind", "snow", "star", "moon", "fish", "bird", "dog", "cat",
    "fast", "slow", "long", "short", "high", "low", "full", "free", "kind", "warm",
    "help", "give", "take", "make", "keep", "find", "call", "ask", "put", "get"
  ],
  medium: [
    "morning", "evening", "journey", "window", "garden", "market", "school", "lesson",
    "family", "friend", "travel", "ticket", "letter", "answer", "question", "picture",
    "weather", "season", "summer", "winter", "autumn", "spring", "village", "street",
    "bridge", "river", "mountain", "forest", "animal", "people", "children", "teacher",
    "student", "doctor", "driver", "farmer", "baker", "dinner", "breakfast", "kitchen",
    "bottle", "basket", "pocket", "mirror", "candle", "blanket", "pillow", "shoulder",
    "brother", "sister", "mother", "father", "uncle", "cousin", "neighbour", "welcome",
    "simple", "happy", "quiet", "bright", "gentle", "honest", "brave", "clever"
  ],
  hard: [
    "Pakistan,", "Lahore.", "Karachi!", "Sahiwal?", "Monday,", "Friday.", "December!",
    "beautiful,", "important.", "different?", "remember,", "practice.", "understand!",
    "together,", "however.", "because?", "although,", "wonderful.", "yesterday!",
    "tomorrow,", "afternoon.", "midnight?", "elephant,", "giraffe.", "adventure!",
    "knowledge,", "language.", "festival?", "umbrella,", "television.", "telephone!",
    "chocolate,", "sandwich.", "breakfast?", "homework,", "notebook.", "classroom!"
  ]
};

var HISTORY_KEY = "typingTestHistory";
var BEST_KEY = "typingTestBestWpm";
var MAX_HISTORY = 5;

var passageEl = document.getElementById("passage");
var inputEl = document.getElementById("typing-input");
var timeSelect = document.getElementById("time-select");
var difficultySelect = document.getElementById("difficulty-select");
var timeLeftEl = document.getElementById("time-left");
var liveWpmEl = document.getElementById("live-wpm");
var liveAccuracyEl = document.getElementById("live-accuracy");
var liveProgressEl = document.getElementById("live-progress");
var resultsEl = document.getElementById("results");
var bestWpmEl = document.getElementById("best-wpm");
var historyListEl = document.getElementById("history-list");
var historyEmptyEl = document.getElementById("history-empty");
var clearHistoryBtn = document.getElementById("clear-history-btn");

var passage = "";
var timeLimit = 60;
var timeLeft = 60;
var timerId = null;
var started = false;
var finished = false;
var startTime = 0;

function pickWords(list, count) {
  var picked = [];
  var pool = list.slice();
  for (var i = 0; i < count; i++) {
    var index = Math.floor(Math.random() * pool.length);
    picked.push(pool[index]);
    pool.splice(index, 1);
    if (pool.length === 0) pool = list.slice();
  }
  return picked;
}

function buildPassage() {
  var list = WORDS[difficultySelect.value];
  // About 45 words is enough for a minute of typing.
  passage = pickWords(list, 45).join(" ");
  passageEl.innerHTML = "";
  for (var i = 0; i < passage.length; i++) {
    var span = document.createElement("span");
    span.className = "char";
    span.textContent = passage[i];
    passageEl.appendChild(span);
  }
  markCurrent(0);
}

function markCurrent(index) {
  var chars = passageEl.children;
  for (var i = 0; i < chars.length; i++) {
    chars[i].classList.remove("current");
  }
  if (index < chars.length) chars[index].classList.add("current");
}

function countCorrect(typed) {
  var correct = 0;
  for (var i = 0; i < typed.length && i < passage.length; i++) {
    if (typed[i] === passage[i]) correct++;
  }
  return correct;
}

function updateLiveStats() {
  var typed = inputEl.value;
  var correct = countCorrect(typed);
  var wrong = typed.length - correct;
  var chars = passageEl.children;

  for (var i = 0; i < chars.length; i++) {
    chars[i].classList.remove("correct", "wrong");
    if (i < typed.length) {
      chars[i].classList.add(typed[i] === passage[i] ? "correct" : "wrong");
    }
  }
  markCurrent(typed.length);

  var minutes = (Date.now() - startTime) / 60000;
  var wpm = minutes > 0 ? Math.round(correct / 5 / minutes) : 0;
  var accuracy = typed.length > 0 ? Math.round((correct / typed.length) * 100) : 100;
  var progress = Math.round((typed.length / passage.length) * 100);

  liveWpmEl.textContent = wpm;
  liveAccuracyEl.textContent = accuracy + "%";
  liveProgressEl.textContent = Math.min(progress, 100) + "%";

  return { correct: correct, wrong: wrong, wpm: wpm, accuracy: accuracy };
}

function startTimer() {
  started = true;
  startTime = Date.now();
  timerId = setInterval(function () {
    timeLeft--;
    timeLeftEl.textContent = timeLeft;
    if (timeLeft <= 0) finishTest();
  }, 1000);
}

function finishTest() {
  if (finished) return;
  finished = true;
  clearInterval(timerId);
  inputEl.disabled = true;
  timeLeftEl.textContent = 0;

  var stats = updateLiveStats();
  var minutes = Math.max((Date.now() - startTime) / 60000, 1 / 60);
  // Final WPM uses the time actually spent typing.
  var finalWpm = Math.round(stats.correct / 5 / minutes);

  document.getElementById("final-wpm").textContent = finalWpm;
  document.getElementById("final-accuracy").textContent = stats.accuracy + "%";
  document.getElementById("final-correct").textContent = stats.correct;
  document.getElementById("final-wrong").textContent = stats.wrong;
  document.getElementById("result-note").textContent = resultNote(finalWpm, stats.accuracy);
  resultsEl.hidden = false;

  saveResult(finalWpm, stats.accuracy);
  renderHistory();
  renderBest();
}

function resultNote(wpm, accuracy) {
  if (wpm >= 50 && accuracy >= 95) return "Fast and accurate — very good typing.";
  if (wpm >= 40) return "Good speed. A little more accuracy and the score climbs fast.";
  if (wpm >= 25) return "A solid start. Short daily practice is the quickest way to improve.";
  return "Take it slow and aim for accuracy first — speed follows on its own.";
}

function loadHistory() {
  try {
    var saved = JSON.parse(localStorage.getItem(HISTORY_KEY));
    return Array.isArray(saved) ? saved : [];
  } catch (e) {
    return [];
  }
}

function saveResult(wpm, accuracy) {
  var history = loadHistory();
  history.unshift({
    wpm: wpm,
    accuracy: accuracy,
    time: timeLimit,
    difficulty: difficultySelect.value,
    date: new Date().toLocaleString()
  });
  history = history.slice(0, MAX_HISTORY);
  localStorage.setItem(HISTORY_KEY, JSON.stringify(history));

  var best = parseInt(localStorage.getItem(BEST_KEY), 10);
  if (isNaN(best) || wpm > best) localStorage.setItem(BEST_KEY, String(wpm));
}

function renderHistory() {
  var history = loadHistory();
  historyListEl.innerHTML = "";
  historyEmptyEl.hidden = history.length > 0;
  clearHistoryBtn.hidden = history.length === 0;
  history.forEach(function (entry) {
    var item = document.createElement("li");
    var main = document.createElement("span");
    main.textContent = entry.wpm + " WPM, " + entry.accuracy + "% accuracy — " +
      entry.time + "s, " + entry.difficulty;
    var date = document.createElement("span");
    date.className = "date";
    date.textContent = entry.date;
    item.appendChild(main);
    item.appendChild(date);
    historyListEl.appendChild(item);
  });
}

function renderBest() {
  var best = localStorage.getItem(BEST_KEY);
  bestWpmEl.textContent = best ? best + " WPM" : "—";
}

function resetTest(newPassage) {
  clearInterval(timerId);
  started = false;
  finished = false;
  timeLimit = parseInt(timeSelect.value, 10);
  timeLeft = timeLimit;
  timeLeftEl.textContent = timeLeft;
  liveWpmEl.textContent = "0";
  liveAccuracyEl.textContent = "100%";
  liveProgressEl.textContent = "0%";
  resultsEl.hidden = true;
  inputEl.value = "";
  inputEl.disabled = false;
  if (newPassage) buildPassage();
  else {
    // Keep the same passage but clear the colours.
    var chars = passageEl.children;
    for (var i = 0; i < chars.length; i++) {
      chars[i].classList.remove("correct", "wrong");
    }
    markCurrent(0);
  }
  inputEl.focus();
}

inputEl.addEventListener("input", function () {
  if (finished) return;
  if (!started) startTimer();
  var stats = updateLiveStats();
  if (inputEl.value.length >= passage.length) finishTest();
});

inputEl.addEventListener("paste", function (e) {
  e.preventDefault();
});

document.getElementById("restart-btn").addEventListener("click", function () {
  resetTest(false);
});

document.getElementById("new-text-btn").addEventListener("click", function () {
  resetTest(true);
});

timeSelect.addEventListener("change", function () {
  resetTest(false);
});

difficultySelect.addEventListener("change", function () {
  resetTest(true);
});

clearHistoryBtn.addEventListener("click", function () {
  localStorage.removeItem(HISTORY_KEY);
  renderHistory();
});

buildPassage();
resetTest(false);
renderHistory();
renderBest();
