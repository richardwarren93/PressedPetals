import { useState } from 'react';
import { useStore } from '../hooks/useStore';
import { updateBookStatus, logSession, deleteBook } from '../services/store';
import PaperCard from '../components/PaperCard';
import ProgressRing from '../components/ProgressRing';
import { ChevronLeftIcon, TrashIcon } from '../components/Icons';

const STATUS_OPTIONS = [
  { value: 'wantToRead', label: 'Want to Read', color: 'var(--faded-gold)' },
  { value: 'reading', label: 'Reading', color: 'var(--sage)' },
  { value: 'finished', label: 'Finished', color: 'var(--terracotta)' },
];

export default function BookDetail({ bookId, onBack }) {
  const { books, sessions } = useStore();
  const book = books.find(b => b.id === bookId);
  const [showLogInput, setShowLogInput] = useState(false);
  const [pagesInput, setPagesInput] = useState('');
  const [showStatusMenu, setShowStatusMenu] = useState(false);
  const [confirmDelete, setConfirmDelete] = useState(false);

  if (!book) return null;

  const bookSessions = sessions.filter(s => s.bookId === bookId).sort((a, b) => new Date(b.date) - new Date(a.date));
  const progress = book.pageCount > 0 ? book.currentPage / book.pageCount : 0;
  const statusInfo = STATUS_OPTIONS.find(s => s.value === book.status);

  const dateAdded = new Date(book.dateAdded).toLocaleDateString('en-US', {
    month: 'long', day: 'numeric', hour: 'numeric', minute: '2-digit',
  });

  const handleLog = () => {
    const pages = parseInt(pagesInput);
    if (!pages || pages <= 0) return;
    logSession(bookId, pages);
    setPagesInput('');
    setShowLogInput(false);
  };

  const handleDelete = () => {
    deleteBook(bookId);
    onBack();
  };

  return (
    <div style={{ paddingBottom: 100 }}>
      {/* Nav bar */}
      <div style={{ display: 'flex', alignItems: 'center', padding: '12px 8px' }}>
        <button className="btn btn-ghost" onClick={onBack} style={{ display: 'flex', alignItems: 'center', gap: 4 }}>
          <ChevronLeftIcon /> <span style={{ fontSize: 15 }}>Back</span>
        </button>
        <span style={{ flex: 1 }} />
        <button className="btn btn-ghost" onClick={() => setConfirmDelete(true)} style={{ color: 'var(--terracotta)', opacity: 0.6 }}>
          <TrashIcon size={18} />
        </button>
      </div>

      {/* Cover */}
      <div style={{ padding: '0 60px', marginBottom: 24 }}>
        <PaperCard>
          <div style={{ padding: 16, display: 'flex', justifyContent: 'center' }}>
            {book.coverURL ? (
              <img src={book.coverURL} alt={book.title} style={{
                maxHeight: 280, borderRadius: 4, boxShadow: '0 4px 12px rgba(107,91,74,0.15)',
              }} />
            ) : (
              <div style={{
                height: 200, width: '100%', display: 'flex', flexDirection: 'column',
                alignItems: 'center', justifyContent: 'center', color: 'var(--sage)', opacity: 0.3,
              }}>
                <svg width={48} height={48} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5">
                  <path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20" />
                  <path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z" />
                </svg>
              </div>
            )}
          </div>
        </PaperCard>
      </div>

      {/* Title & author */}
      <div style={{ textAlign: 'center', padding: '0 24px', marginBottom: 16 }}>
        <h1 className="display" style={{ fontSize: 24, margin: 0 }}>{book.title}</h1>
        <p className="italic" style={{ fontSize: 15, color: 'var(--deep-brown-60)', marginTop: 4 }}>{book.author}</p>
      </div>

      {/* Pressed on */}
      <div style={{ textAlign: 'center', marginBottom: 16, color: 'var(--deep-brown-40)' }}>
        <p className="body-text" style={{ fontSize: 13, margin: 0 }}>Pressed on</p>
        <p className="body-text" style={{ fontSize: 14, margin: 0, color: 'var(--olive)' }}>{dateAdded}</p>
      </div>

      {/* Status pill */}
      <div style={{ textAlign: 'center', marginBottom: 24, position: 'relative' }}>
        <button
          className="btn"
          onClick={() => setShowStatusMenu(!showStatusMenu)}
          style={{ background: statusInfo.color, color: 'var(--cream)', fontSize: 13 }}
        >
          {statusInfo.label}
        </button>

        {showStatusMenu && (
          <div style={{
            position: 'absolute', top: '100%', left: '50%', transform: 'translateX(-50%)',
            marginTop: 8, background: 'var(--cream)', borderRadius: 12,
            boxShadow: 'var(--shadow-lifted)', overflow: 'hidden', zIndex: 10,
          }}>
            {STATUS_OPTIONS.map(opt => (
              <button
                key={opt.value}
                onClick={() => { updateBookStatus(bookId, opt.value); setShowStatusMenu(false); }}
                style={{
                  display: 'block', width: '100%', padding: '10px 24px',
                  border: 'none', background: book.status === opt.value ? 'rgba(139,154,107,0.1)' : 'none',
                  cursor: 'pointer', fontFamily: 'var(--font-body)', fontSize: 14,
                  color: 'var(--olive)', textAlign: 'left',
                }}
              >
                <span style={{
                  display: 'inline-block', width: 8, height: 8, borderRadius: 4,
                  background: opt.color, marginRight: 8,
                }} />
                {opt.label}
              </button>
            ))}
          </div>
        )}
      </div>

      {/* Progress section */}
      {book.status !== 'wantToRead' && (
        <div style={{ padding: '0 16px', marginBottom: 20 }}>
          <PaperCard>
            <div style={{ display: 'flex', alignItems: 'center', gap: 20, padding: 20 }}>
              <ProgressRing progress={progress}>
                <span className="display" style={{ fontSize: 18 }}>{Math.round(progress * 100)}%</span>
                {book.pageCount > 0 && (
                  <span className="body-text" style={{ fontSize: 10, color: 'var(--deep-brown-60)' }}>
                    {book.currentPage}/{book.pageCount}
                  </span>
                )}
              </ProgressRing>

              <div>
                {book.pageCount > 0 && (
                  <p className="body-text" style={{ fontSize: 14, margin: '0 0 4px' }}>
                    {book.pageCount - book.currentPage} pages left
                  </p>
                )}
                <p className="body-text" style={{ fontSize: 13, color: 'var(--deep-brown-60)', margin: '0 0 2px' }}>
                  {bookSessions.length} sessions
                </p>
                <p className="body-text" style={{ fontSize: 13, color: 'var(--deep-brown-60)', margin: 0 }}>
                  {bookSessions.reduce((s, ses) => s + ses.pagesRead, 0)} pages read
                </p>
              </div>
            </div>
          </PaperCard>
        </div>
      )}

      {/* Log reading button */}
      {book.status === 'reading' && (
        <div style={{ textAlign: 'center', marginBottom: 24 }}>
          {!showLogInput ? (
            <button className="btn btn-primary" onClick={() => setShowLogInput(true)}>
              Log Reading
            </button>
          ) : (
            <div style={{ display: 'flex', gap: 8, justifyContent: 'center', alignItems: 'center' }}>
              <input
                autoFocus
                type="number"
                min="1"
                placeholder="Pages read"
                value={pagesInput}
                onChange={e => setPagesInput(e.target.value)}
                onKeyDown={e => e.key === 'Enter' && handleLog()}
                style={{
                  width: 120, padding: '8px 12px', border: '1.5px solid var(--sage)',
                  borderRadius: 12, background: 'var(--cream)', fontFamily: 'var(--font-body)',
                  fontSize: 14, color: 'var(--olive)', outline: 'none', textAlign: 'center',
                }}
              />
              <button className="btn btn-primary" onClick={handleLog}>Log</button>
              <button className="btn btn-ghost" onClick={() => setShowLogInput(false)} style={{ fontSize: 13 }}>Cancel</button>
            </div>
          )}
        </div>
      )}

      {/* Description */}
      {book.description && (
        <div style={{ padding: '0 16px', marginBottom: 20 }}>
          <PaperCard>
            <div style={{ padding: 16 }}>
              <h3 className="display" style={{ fontSize: 17, margin: '0 0 8px' }}>About</h3>
              <p className="body-text" style={{
                fontSize: 13, lineHeight: 1.6, color: 'var(--deep-brown-60)', margin: 0,
                overflow: 'hidden', display: '-webkit-box', WebkitLineClamp: 6, WebkitBoxOrient: 'vertical',
              }}>{book.description}</p>
            </div>
          </PaperCard>
        </div>
      )}

      {/* Reading log */}
      {bookSessions.length > 0 && (
        <div style={{ padding: '0 16px', marginBottom: 20 }}>
          <PaperCard>
            <div style={{ padding: 16 }}>
              <h3 className="display" style={{ fontSize: 17, margin: '0 0 12px' }}>Reading Log</h3>
              {bookSessions.slice(0, 5).map(ses => (
                <div key={ses.id} style={{ display: 'flex', alignItems: 'center', marginBottom: 8 }}>
                  <span className="body-text" style={{ fontSize: 13, flex: 1 }}>
                    {new Date(ses.date).toLocaleDateString('en-US', { month: 'short', day: 'numeric' })}
                  </span>
                  <span className="body-text" style={{ fontSize: 13, color: 'var(--sage)' }}>
                    +{ses.pagesRead} pages
                  </span>
                </div>
              ))}
            </div>
          </PaperCard>
        </div>
      )}

      {/* Delete confirmation */}
      {confirmDelete && (
        <div className="modal-overlay" onClick={() => setConfirmDelete(false)}>
          <div style={{
            background: 'var(--cream)', borderRadius: 16, padding: 24,
            margin: 'auto', maxWidth: 300, textAlign: 'center',
            boxShadow: 'var(--shadow-lifted)',
          }} onClick={e => e.stopPropagation()}>
            <p className="body-text" style={{ fontSize: 15, marginBottom: 16 }}>
              Remove "{book.title}" from your library?
            </p>
            <div style={{ display: 'flex', gap: 8, justifyContent: 'center' }}>
              <button className="btn btn-secondary" onClick={() => setConfirmDelete(false)}>Cancel</button>
              <button className="btn btn-primary" onClick={handleDelete} style={{ background: 'var(--terracotta)' }}>Remove</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
