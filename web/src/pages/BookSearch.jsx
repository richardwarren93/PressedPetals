import { useState, useRef, useCallback } from 'react';
import { searchBooks } from '../services/googleBooks';
import { addBook } from '../services/store';
import { SearchIcon, XIcon, PlusIcon } from '../components/Icons';

export default function BookSearch({ onClose }) {
  const [query, setQuery] = useState('');
  const [results, setResults] = useState([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);
  const [toast, setToast] = useState(null);
  const debounceRef = useRef(null);

  const doSearch = useCallback(async (q) => {
    if (!q.trim()) { setResults([]); return; }
    setLoading(true);
    setError(null);
    try {
      const res = await searchBooks(q);
      setResults(res);
    } catch (e) {
      setError(e.message);
    }
    setLoading(false);
  }, []);

  const handleInput = (val) => {
    setQuery(val);
    clearTimeout(debounceRef.current);
    if (!val.trim()) { setResults([]); return; }
    debounceRef.current = setTimeout(() => doSearch(val), 400);
  };

  const handleAdd = (result) => {
    addBook({
      title: result.title,
      author: result.author,
      coverURL: result.coverURL,
      isbn: result.isbn,
      pageCount: result.pageCount,
      description: result.description,
    });
    setToast(result.title);
    setTimeout(() => setToast(null), 2000);
  };

  return (
    <div className="modal-overlay" onClick={(e) => e.target === e.currentTarget && onClose()}>
      <div className="modal-sheet">
        <div className="modal-handle" />

        {/* Header */}
        <div style={{ display: 'flex', alignItems: 'center', padding: '8px 16px 4px' }}>
          <button className="btn btn-ghost" onClick={onClose} style={{ color: 'var(--terracotta)' }}>Close</button>
          <h2 className="display" style={{ flex: 1, textAlign: 'center', fontSize: 18, margin: 0 }}>Add Book</h2>
          <div style={{ width: 60 }} />
        </div>

        {/* Search bar */}
        <div style={{
          display: 'flex', alignItems: 'center', gap: 8,
          margin: '12px 16px', padding: '10px 14px',
          background: 'var(--cream)', borderRadius: 12,
        }}>
          <SearchIcon style={{ color: 'var(--sage)', flexShrink: 0 }} />
          <input
            autoFocus
            type="text"
            placeholder="Search books..."
            value={query}
            onChange={e => handleInput(e.target.value)}
            style={{
              flex: 1, border: 'none', outline: 'none', background: 'none',
              fontFamily: 'var(--font-body)', fontSize: 15, color: 'var(--olive)',
            }}
          />
          {query && (
            <button onClick={() => { setQuery(''); setResults([]); }} style={{ border: 'none', background: 'none', cursor: 'pointer', padding: 0 }}>
              <XIcon size={16} style={{ color: 'var(--deep-brown-40)' }} />
            </button>
          )}
        </div>

        {/* Content */}
        <div style={{ maxHeight: '60dvh', overflowY: 'auto', paddingBottom: 24 }}>
          {loading && (
            <div style={{ textAlign: 'center', padding: '40px 0' }}>
              <div className="italic" style={{ fontSize: 14, color: 'var(--deep-brown-60)' }}>Searching...</div>
            </div>
          )}

          {error && (
            <div style={{ textAlign: 'center', padding: '40px 20px', color: 'var(--terracotta)' }}>
              <p className="body-text" style={{ fontSize: 14 }}>{error}</p>
            </div>
          )}

          {!loading && !error && results.length === 0 && query && (
            <div style={{ textAlign: 'center', padding: '40px 0' }}>
              <SearchIcon size={32} style={{ color: 'var(--sage)', opacity: 0.4 }} />
              <p className="body-text" style={{ fontSize: 15, color: 'var(--deep-brown-60)', marginTop: 8 }}>No books found</p>
            </div>
          )}

          {!loading && !error && results.length === 0 && !query && (
            <div style={{ textAlign: 'center', padding: '40px 0' }}>
              <svg width={40} height={40} viewBox="0 0 24 24" fill="none" stroke="var(--sage)" strokeWidth="1.2" style={{ opacity: 0.3 }}>
                <path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20" />
                <path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z" />
              </svg>
              <p className="body-text" style={{ fontSize: 15, color: 'var(--deep-brown-60)', marginTop: 8 }}>
                Search by title, author, or ISBN
              </p>
            </div>
          )}

          {results.map(result => (
            <div
              key={result.googleId}
              onClick={() => handleAdd(result)}
              style={{
                display: 'flex', alignItems: 'center', gap: 12,
                padding: '10px 16px', cursor: 'pointer',
                transition: 'background 0.15s',
              }}
              onMouseEnter={e => e.currentTarget.style.background = 'rgba(139,154,107,0.06)'}
              onMouseLeave={e => e.currentTarget.style.background = 'transparent'}
            >
              {/* Thumb */}
              <div style={{
                width: 48, height: 68, borderRadius: 3, overflow: 'hidden',
                background: 'var(--parchment)', flexShrink: 0,
                display: 'flex', alignItems: 'center', justifyContent: 'center',
              }}>
                {result.coverURL ? (
                  <img src={result.coverURL} alt="" style={{ width: '100%', height: '100%', objectFit: 'cover' }} />
                ) : (
                  <svg width={16} height={16} viewBox="0 0 24 24" fill="none" stroke="var(--sage)" strokeWidth="1.5" style={{ opacity: 0.4 }}>
                    <path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20" /><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z" />
                  </svg>
                )}
              </div>

              {/* Info */}
              <div style={{ flex: 1, minWidth: 0 }}>
                <p className="body-text" style={{
                  fontSize: 14, margin: 0, lineHeight: 1.3,
                  overflow: 'hidden', display: '-webkit-box', WebkitLineClamp: 2, WebkitBoxOrient: 'vertical',
                }}>{result.title}</p>
                <p className="italic" style={{
                  fontSize: 12, margin: '2px 0 0', color: 'var(--deep-brown-60)',
                  whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis',
                }}>{result.author}</p>
                {result.pageCount > 0 && (
                  <p className="body-text" style={{ fontSize: 11, margin: '2px 0 0', color: 'var(--sage)' }}>
                    {result.pageCount} pages
                  </p>
                )}
              </div>

              <PlusIcon size={22} style={{ color: 'var(--terracotta)', flexShrink: 0 }} />
            </div>
          ))}
        </div>

        {/* Toast */}
        {toast && (
          <div className="toast">
            <svg width={16} height={16} viewBox="0 0 24 24" fill="none" stroke="var(--sage)" strokeWidth="2.5" strokeLinecap="round"><path d="M20 6 9 17l-5-5" /></svg>
            <span>Added "{toast.length > 30 ? toast.slice(0, 30) + '...' : toast}"</span>
          </div>
        )}
      </div>
    </div>
  );
}
