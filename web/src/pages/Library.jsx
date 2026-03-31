import { useState, useMemo } from 'react';
import { useStore } from '../hooks/useStore';
import { getStreak } from '../services/store';
import PaperCard from '../components/PaperCard';
import { FlowerIcon, PlusIcon, ChevronLeftIcon, ChevronRightIcon, LeafIcon } from '../components/Icons';

export default function Library({ onOpenSearch, onSelectBook }) {
  const { books, sessions } = useStore();
  const [monthOffset, setMonthOffset] = useState(0);
  const streak = getStreak();

  const selectedDate = useMemo(() => {
    const d = new Date();
    d.setMonth(d.getMonth() + monthOffset);
    return d;
  }, [monthOffset]);

  const monthLabel = selectedDate.toLocaleDateString('en-US', { month: 'long', year: 'numeric' });

  const booksForMonth = useMemo(() => {
    return books.filter(b => {
      const d = new Date(b.dateAdded);
      return d.getMonth() === selectedDate.getMonth() && d.getFullYear() === selectedDate.getFullYear();
    });
  }, [books, selectedDate]);

  const statusColor = (status) => {
    switch (status) {
      case 'reading': return 'var(--sage)';
      case 'finished': return 'var(--terracotta)';
      default: return 'var(--faded-gold)';
    }
  };

  return (
    <div style={{ paddingBottom: 90 }}>
      {/* Header */}
      <div style={{ display: 'flex', alignItems: 'center', padding: '16px 20px 8px' }}>
        <FlowerIcon size={26} style={{ color: 'var(--sage)' }} />
        <h1 className="display" style={{ flex: 1, textAlign: 'center', fontSize: 26, margin: 0 }}>
          Pressed Petals
        </h1>
        <button className="btn-ghost btn" onClick={onOpenSearch} style={{ padding: 4 }}>
          <PlusIcon size={24} />
        </button>
      </div>

      {/* Date navigator */}
      <div style={{ display: 'flex', alignItems: 'center', padding: '4px 24px 12px' }}>
        <button className="btn-ghost btn" onClick={() => setMonthOffset(m => m - 1)} style={{ padding: 4 }}>
          <ChevronLeftIcon />
        </button>
        <span className="body-text" style={{ flex: 1, textAlign: 'center', fontSize: 15 }}>{monthLabel}</span>
        <button className="btn-ghost btn" onClick={() => setMonthOffset(m => m + 1)} style={{ padding: 4 }}>
          <ChevronRightIcon />
        </button>
      </div>

      {/* Streak banner */}
      {streak > 0 && (
        <div style={{
          display: 'flex', alignItems: 'center', gap: 8,
          margin: '0 16px 16px', padding: '10px 16px',
          background: 'rgba(139,154,107,0.12)', borderRadius: 999,
        }}>
          <LeafIcon size={16} style={{ color: 'var(--sage)' }} />
          <span className="body-text" style={{ fontSize: 14 }}>{streak} day streak!</span>
          <span style={{ flex: 1 }} />
          <span className="italic" style={{ fontSize: 12, color: 'var(--deep-brown-60)' }}>Keep reading</span>
        </div>
      )}

      {/* Book grid */}
      {booksForMonth.length === 0 ? (
        <div style={{ textAlign: 'center', padding: '80px 20px' }}>
          <BookEmptyIcon />
          <p className="body-text" style={{ fontSize: 15, color: 'var(--deep-brown-60)', marginTop: 12 }}>
            No books this month
          </p>
          <button className="btn btn-secondary" style={{ marginTop: 16 }} onClick={onOpenSearch}>
            <PlusIcon size={16} /> Add a Book
          </button>
        </div>
      ) : (
        <div style={{
          display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 14, padding: '0 16px',
        }}>
          {booksForMonth.map((book, i) => (
            <PaperCard
              key={book.id}
              onClick={() => onSelectBook(book.id)}
              style={{ cursor: 'pointer', animation: `fadeInUp 0.3s ease ${i * 0.05}s both` }}
            >
              <div style={{ padding: 10 }}>
                {/* Cover */}
                <div style={{
                  height: 160, borderRadius: 4, overflow: 'hidden',
                  background: 'var(--parchment)', marginBottom: 8,
                  display: 'flex', alignItems: 'center', justifyContent: 'center',
                }}>
                  {book.coverURL ? (
                    <img
                      src={book.coverURL}
                      alt={book.title}
                      style={{ width: '100%', height: '100%', objectFit: 'cover' }}
                      loading="lazy"
                    />
                  ) : (
                    <div style={{ textAlign: 'center', color: 'var(--sage)', opacity: 0.4 }}>
                      <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5">
                        <path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20" />
                        <path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z" />
                      </svg>
                      <p className="italic" style={{ fontSize: 10, marginTop: 4, maxWidth: 80 }}>{book.title}</p>
                    </div>
                  )}
                </div>

                {/* Status indicator + mini progress */}
                <div style={{ display: 'flex', alignItems: 'center', gap: 4, marginBottom: 4 }}>
                  <div style={{
                    width: 6, height: 6, borderRadius: 3,
                    background: statusColor(book.status),
                  }} />
                  {book.status === 'reading' && book.pageCount > 0 && (
                    <div style={{
                      flex: 1, height: 3, borderRadius: 3,
                      background: 'var(--parchment)', overflow: 'hidden',
                    }}>
                      <div style={{
                        width: `${(book.currentPage / book.pageCount) * 100}%`,
                        height: '100%', borderRadius: 3,
                        background: 'var(--sage)',
                      }} />
                    </div>
                  )}
                  {book.status === 'finished' && (
                    <svg width={12} height={12} viewBox="0 0 24 24" fill="none" stroke="var(--sage)" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
                      <path d="M20 6 9 17l-5-5" />
                    </svg>
                  )}
                </div>

                {/* Title */}
                <p className="body-text" style={{
                  fontSize: 13, lineHeight: 1.3, margin: 0,
                  overflow: 'hidden', display: '-webkit-box',
                  WebkitLineClamp: 2, WebkitBoxOrient: 'vertical',
                }}>{book.title}</p>

                {/* Author */}
                <p className="italic" style={{
                  fontSize: 11, margin: '2px 0 0', color: 'var(--deep-brown-60)',
                  whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis',
                }}>{book.author}</p>
              </div>
            </PaperCard>
          ))}
        </div>
      )}
    </div>
  );
}

function BookEmptyIcon() {
  return (
    <svg width={48} height={48} viewBox="0 0 24 24" fill="none" stroke="var(--sage)" strokeWidth="1.2" strokeLinecap="round" strokeLinejoin="round" style={{ opacity: 0.4 }}>
      <path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20" />
      <path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z" />
    </svg>
  );
}
