// ── LocalStorage-backed data store ──

const STORAGE_KEY = 'pressed-petals';

function loadState() {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (raw) return JSON.parse(raw);
  } catch {}
  return null;
}

function saveState(state) {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
}

const DEFAULT_STATE = {
  books: [],
  sessions: [],
  flowers: [],
  garden: {
    level: 0,
    totalBooksFinished: 0,
    decorations: { bench: false, fountain: false, trellis: false, gazebo: false },
  },
  challenges: [],
};

// ── Flower catalog ──
const FLOWER_CATALOG = [
  { id: 'f1', name: 'Daisy', latin: 'Bellis perennis', rarity: 'common', trigger: 'finishBooks1', desc: 'Finish your first book', emoji: '🌼' },
  { id: 'f2', name: 'Clover', latin: 'Trifolium repens', rarity: 'common', trigger: 'firstSession', desc: 'Log your first reading session', emoji: '☘️' },
  { id: 'f3', name: 'Buttercup', latin: 'Ranunculus acris', rarity: 'common', trigger: 'finishBooks3', desc: 'Finish 3 books', emoji: '🌻' },
  { id: 'f4', name: 'Lavender', latin: 'Lavandula angustifolia', rarity: 'uncommon', trigger: 'finishBooks5', desc: 'Finish 5 books', emoji: '💜' },
  { id: 'f5', name: 'Violet', latin: 'Viola odorata', rarity: 'uncommon', trigger: 'pages500', desc: 'Read 500 pages total', emoji: '💐' },
  { id: 'f6', name: 'Poppy', latin: 'Papaver rhoeas', rarity: 'uncommon', trigger: 'streak7', desc: '7-day reading streak', emoji: '🌺' },
  { id: 'f7', name: 'Morning Glory', latin: 'Ipomoea purpurea', rarity: 'rare', trigger: 'streak14', desc: '14-day reading streak', emoji: '🪻' },
  { id: 'f8', name: 'Rose', latin: 'Rosa gallica', rarity: 'rare', trigger: 'finishBooks10', desc: 'Finish 10 books', emoji: '🌹' },
  { id: 'f9', name: 'Sunflower', latin: 'Helianthus annuus', rarity: 'rare', trigger: 'pages1000', desc: 'Read 1,000 pages total', emoji: '🌻' },
  { id: 'f10', name: 'Forget-Me-Not', latin: 'Myosotis sylvatica', rarity: 'rare', trigger: 'finishInOneDay', desc: 'Finish a book in one day', emoji: '💙' },
  { id: 'f11', name: 'Iris', latin: 'Iris germanica', rarity: 'rare', trigger: 'weeklyChallenge', desc: 'Complete a weekly challenge', emoji: '🫐' },
  { id: 'f12', name: 'Peony', latin: 'Paeonia lactiflora', rarity: 'epic', trigger: 'streak30', desc: '30-day reading streak', emoji: '🌸' },
  { id: 'f13', name: 'Orchid', latin: 'Orchidaceae', rarity: 'epic', trigger: 'streak60', desc: '60-day reading streak', emoji: '🪷' },
  { id: 'f14', name: 'Hibiscus', latin: 'Hibiscus rosa-sinensis', rarity: 'epic', trigger: 'finishBooks25', desc: 'Finish 25 books', emoji: '🌺' },
  { id: 'f15', name: 'Magnolia', latin: 'Magnolia grandiflora', rarity: 'epic', trigger: 'pages5000', desc: 'Read 5,000 pages total', emoji: '🤍' },
  { id: 'f16', name: 'Lotus', latin: 'Nelumbo nucifera', rarity: 'epic', trigger: 'monthlyChallenge', desc: 'Complete a monthly challenge', emoji: '🪷' },
  { id: 'f17', name: 'Night Jasmine', latin: 'Cestrum nocturnum', rarity: 'rare', trigger: 'nightOwl', desc: 'Read past midnight', emoji: '🌙' },
  { id: 'f18', name: 'Cherry Blossom', latin: 'Prunus serrulata', rarity: 'legendary', trigger: 'streak100', desc: '100-day reading streak', emoji: '🌸' },
  { id: 'f19', name: 'Edelweiss', latin: 'Leontopodium nivale', rarity: 'legendary', trigger: 'genreDiversity5', desc: 'Read 5 different authors', emoji: '⭐' },
  { id: 'f20', name: 'Passion Flower', latin: 'Passiflora incarnata', rarity: 'epic', trigger: 'bookworm', desc: 'Read 3+ hours in one session', emoji: '🔥' },
];

// ── Garden levels ──
export const GARDEN_LEVELS = [
  { level: 0, name: 'Windowsill', books: 0, slots: 3, desc: 'A sunny windowsill with room for a few pots' },
  { level: 1, name: 'Balcony', books: 3, slots: 6, desc: 'A cozy balcony with planters and hanging baskets' },
  { level: 2, name: 'Garden Bed', books: 8, slots: 12, desc: 'A proper garden bed with rich soil' },
  { level: 3, name: 'Meadow', books: 15, slots: 20, desc: 'A sprawling meadow full of wildflowers' },
  { level: 4, name: 'Botanical Garden', books: 30, slots: 40, desc: 'A magnificent botanical garden' },
];

// ── Initialize ──
let _state = loadState();
if (!_state) {
  _state = {
    ...DEFAULT_STATE,
    flowers: FLOWER_CATALOG.map(f => ({ ...f, unlocked: false, dateUnlocked: null })),
  };
  saveState(_state);
}
// Migrate: ensure flowers exist
if (!_state.flowers || _state.flowers.length === 0) {
  _state.flowers = FLOWER_CATALOG.map(f => ({ ...f, unlocked: false, dateUnlocked: null }));
  saveState(_state);
}

let _listeners = [];
let _snapshot = { ..._state };

function notify() {
  saveState(_state);
  _snapshot = { ..._state };
  _listeners.forEach(fn => fn());
}

export function subscribe(fn) {
  _listeners.push(fn);
  return () => { _listeners = _listeners.filter(l => l !== fn); };
}

export function getState() {
  return _snapshot;
}

// ── Book CRUD ──
export function addBook(book) {
  const newBook = {
    id: crypto.randomUUID(),
    title: book.title,
    author: book.author,
    coverURL: book.coverURL || null,
    isbn: book.isbn || null,
    pageCount: book.pageCount || 0,
    currentPage: 0,
    status: 'wantToRead',
    dateAdded: new Date().toISOString(),
    dateStarted: null,
    dateFinished: null,
    description: book.description || null,
  };
  _state.books.push(newBook);
  notify();
  return newBook;
}

export function updateBook(id, updates) {
  const idx = _state.books.findIndex(b => b.id === id);
  if (idx === -1) return;
  _state.books[idx] = { ..._state.books[idx], ...updates };
  notify();
}

export function updateBookStatus(id, status) {
  const book = _state.books.find(b => b.id === id);
  if (!book) return;
  book.status = status;
  if (status === 'reading' && !book.dateStarted) book.dateStarted = new Date().toISOString();
  if (status === 'finished') {
    book.dateFinished = new Date().toISOString();
    book.currentPage = book.pageCount;
  }
  notify();
  checkGamification();
}

export function deleteBook(id) {
  _state.books = _state.books.filter(b => b.id !== id);
  _state.sessions = _state.sessions.filter(s => s.bookId !== id);
  notify();
}

// ── Reading sessions ──
export function logSession(bookId, pagesRead, durationSeconds = null) {
  const session = {
    id: crypto.randomUUID(),
    bookId,
    date: new Date().toISOString(),
    pagesRead,
    durationSeconds,
  };
  _state.sessions.push(session);

  // Update book progress
  const book = _state.books.find(b => b.id === bookId);
  if (book) {
    book.currentPage = Math.min(book.currentPage + pagesRead, book.pageCount);
    if (book.currentPage >= book.pageCount && book.pageCount > 0) {
      book.status = 'finished';
      book.dateFinished = new Date().toISOString();
    }
  }
  notify();
  checkGamification();
  return session;
}

// ── Streaks ──
export function getStreak() {
  const sessions = _state.sessions;
  if (sessions.length === 0) return 0;

  const today = new Date();
  today.setHours(0, 0, 0, 0);

  const days = [...new Set(sessions.map(s => {
    const d = new Date(s.date);
    d.setHours(0, 0, 0, 0);
    return d.getTime();
  }))].sort((a, b) => b - a);

  const mostRecent = days[0];
  const diffDays = Math.round((today.getTime() - mostRecent) / 86400000);
  if (diffDays > 1) return 0;

  let streak = 1;
  for (let i = 1; i < days.length; i++) {
    const diff = Math.round((days[i - 1] - days[i]) / 86400000);
    if (diff === 1) streak++;
    else if (diff > 1) break;
  }
  return streak;
}

// ── Challenges ──
const WEEKLY_TEMPLATES = [
  { title: 'Page Turner', desc: 'Read 100 pages this week', target: 100 },
  { title: 'Daily Reader', desc: 'Read every day this week', target: 7 },
  { title: 'Session Pro', desc: 'Log 5 reading sessions', target: 5 },
];

const MONTHLY_TEMPLATES = [
  { title: 'Book Binge', desc: 'Finish 2 books this month', target: 2 },
  { title: 'Marathon Reader', desc: 'Read 500 pages this month', target: 500 },
  { title: 'Consistent Reader', desc: 'Read 20 days this month', target: 20 },
];

export function generateChallenges() {
  const now = new Date();
  const weekEnd = new Date(now.getTime() + 7 * 86400000);
  const monthEnd = new Date(now.getTime() + 30 * 86400000);

  const wt = WEEKLY_TEMPLATES[Math.floor(Math.random() * WEEKLY_TEMPLATES.length)];
  const mt = MONTHLY_TEMPLATES[Math.floor(Math.random() * MONTHLY_TEMPLATES.length)];

  const newChallenges = [
    { id: crypto.randomUUID(), ...wt, type: 'weekly', current: 0, start: now.toISOString(), end: weekEnd.toISOString(), completed: false, flower: 'Iris' },
    { id: crypto.randomUUID(), ...mt, type: 'monthly', current: 0, start: now.toISOString(), end: monthEnd.toISOString(), completed: false, flower: 'Lotus' },
  ];
  _state.challenges.push(...newChallenges);
  notify();
}

// ── Gamification ──
function checkGamification() {
  const books = _state.books;
  const sessions = _state.sessions;
  const finished = books.filter(b => b.status === 'finished').length;
  const totalPages = sessions.reduce((sum, s) => sum + s.pagesRead, 0);
  const streak = getStreak();
  const uniqueAuthors = new Set(books.filter(b => b.status === 'finished').map(b => b.author)).size;
  let unlocked = [];

  const checks = {
    firstSession: sessions.length > 0,
    finishBooks1: finished >= 1,
    finishBooks3: finished >= 3,
    finishBooks5: finished >= 5,
    finishBooks10: finished >= 10,
    finishBooks25: finished >= 25,
    streak7: streak >= 7,
    streak14: streak >= 14,
    streak30: streak >= 30,
    streak60: streak >= 60,
    streak100: streak >= 100,
    pages500: totalPages >= 500,
    pages1000: totalPages >= 1000,
    pages5000: totalPages >= 5000,
    genreDiversity5: uniqueAuthors >= 5,
    nightOwl: sessions.some(s => new Date(s.date).getHours() < 4),
    bookworm: sessions.some(s => s.durationSeconds && s.durationSeconds >= 10800),
    finishInOneDay: books.some(b => {
      if (!b.dateStarted || !b.dateFinished) return false;
      const start = new Date(b.dateStarted); start.setHours(0,0,0,0);
      const end = new Date(b.dateFinished); end.setHours(0,0,0,0);
      return start.getTime() === end.getTime();
    }),
  };

  for (const flower of _state.flowers) {
    if (flower.unlocked) continue;
    if (checks[flower.trigger]) {
      flower.unlocked = true;
      flower.dateUnlocked = new Date().toISOString();
      unlocked.push(flower);
    }
  }

  // Garden level
  const g = _state.garden;
  g.totalBooksFinished = finished;
  for (let i = GARDEN_LEVELS.length - 1; i >= 0; i--) {
    if (finished >= GARDEN_LEVELS[i].books) { g.level = i; break; }
  }
  if (finished >= 5) g.decorations.bench = true;
  if (finished >= 10) g.decorations.fountain = true;
  if (finished >= 20) g.decorations.trellis = true;
  if (finished >= 35) g.decorations.gazebo = true;

  if (unlocked.length > 0) notify();
  return unlocked;
}

export { FLOWER_CATALOG };
