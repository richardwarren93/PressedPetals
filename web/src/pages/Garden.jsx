import { useMemo } from 'react';
import { useStore } from '../hooks/useStore';
import { GARDEN_LEVELS } from '../services/store';
import PaperCard from '../components/PaperCard';
import { CheckIcon } from '../components/Icons';

// Deterministic pseudo-random from string
function hash(str) {
  let h = 0;
  for (let i = 0; i < str.length; i++) h = ((h << 5) - h + str.charCodeAt(i)) | 0;
  return Math.abs(h);
}

const FLOWER_EMOJIS = ['🌸', '🌺', '🌻', '🌹', '💐', '🪻', '🌼', '🌷', '💮', '🏵️'];
const BUD_EMOJI = '🌱';

const DECORATIONS = [
  { key: 'bench', emoji: '🪑', label: 'Bench', req: 'Finish 5 books' },
  { key: 'fountain', emoji: '⛲', label: 'Fountain', req: 'Finish 10 books' },
  { key: 'trellis', emoji: '🏗️', label: 'Trellis', req: 'Finish 20 books' },
  { key: 'gazebo', emoji: '🏛️', label: 'Gazebo', req: 'Finish 35 books' },
];

export default function GardenPage() {
  const { books, garden } = useStore();

  const finished = books.filter(b => b.status === 'finished');
  const reading = books.filter(b => b.status === 'reading');
  const levelInfo = GARDEN_LEVELS[garden.level] || GARDEN_LEVELS[0];
  const nextLevel = GARDEN_LEVELS[garden.level + 1];

  const progressToNext = nextLevel
    ? Math.min(1, (garden.totalBooksFinished - levelInfo.books) / (nextLevel.books - levelInfo.books))
    : 1;

  const sprites = useMemo(() => {
    const items = [];
    finished.forEach(book => {
      const h = hash(book.title);
      items.push({
        id: book.id,
        title: book.title,
        emoji: FLOWER_EMOJIS[h % FLOWER_EMOJIS.length],
        x: (h % 850) / 10 + 5,
        y: (hash(book.title + 'y') % 550) / 10 + 15,
        size: 24 + Math.min(book.pageCount / 500, 1) * 14,
        type: 'flower',
      });
    });
    reading.forEach(book => {
      const h = hash(book.title + 'bud');
      items.push({
        id: book.id,
        title: book.title,
        emoji: BUD_EMOJI,
        x: (h % 800) / 10 + 10,
        y: (hash(book.title + 'budy') % 400) / 10 + 30,
        size: 18,
        type: 'bud',
      });
    });
    return items;
  }, [finished, reading]);

  return (
    <div style={{ paddingBottom: 100 }}>
      {/* Header */}
      <div style={{ textAlign: 'center', padding: '20px 16px 8px' }}>
        <h1 className="display" style={{ fontSize: 22, margin: 0 }}>My Garden</h1>
      </div>

      {/* Level info */}
      <div style={{ textAlign: 'center', marginBottom: 16 }}>
        <h2 className="display" style={{ fontSize: 19, margin: 0 }}>{levelInfo.name}</h2>
        <p className="italic" style={{ fontSize: 13, color: 'var(--deep-brown-60)', marginTop: 2 }}>
          {levelInfo.desc}
        </p>
      </div>

      {/* Garden canvas */}
      <div style={{ padding: '0 16px', marginBottom: 20 }}>
        <PaperCard>
          <div style={{
            position: 'relative', height: 360, overflow: 'hidden',
            background: 'linear-gradient(180deg, var(--cream) 70%, rgba(139,154,107,0.15) 100%)',
          }}>
            {/* Decorations */}
            {garden.decorations.bench && (
              <span style={{ position: 'absolute', right: '12%', bottom: '18%', fontSize: 22 }}>🪑</span>
            )}
            {garden.decorations.fountain && (
              <span style={{ position: 'absolute', left: '45%', top: '10%', fontSize: 24 }}>⛲</span>
            )}
            {garden.decorations.trellis && (
              <span style={{ position: 'absolute', left: '8%', top: '25%', fontSize: 20 }}>🌿</span>
            )}
            {garden.decorations.gazebo && (
              <span style={{ position: 'absolute', right: '8%', top: '12%', fontSize: 26 }}>🏛️</span>
            )}

            {/* Flower/bud sprites */}
            {sprites.map(sprite => (
              <div
                key={sprite.id}
                title={sprite.title}
                style={{
                  position: 'absolute',
                  left: `${sprite.x}%`,
                  top: `${sprite.y}%`,
                  display: 'flex', flexDirection: 'column', alignItems: 'center',
                  animation: sprite.type === 'flower' ? 'scaleIn 0.4s ease both' : undefined,
                  cursor: 'default',
                }}
              >
                <span style={{ fontSize: sprite.size }}>{sprite.emoji}</span>
                {sprite.type === 'flower' && (
                  <div style={{
                    width: 2, height: 14,
                    background: 'var(--sage)', opacity: 0.5,
                    borderRadius: 1,
                  }} />
                )}
                <span style={{
                  fontSize: 7, color: 'var(--deep-brown-40)',
                  maxWidth: 56, textAlign: 'center',
                  overflow: 'hidden', whiteSpace: 'nowrap', textOverflow: 'ellipsis',
                }}>{sprite.title}</span>
              </div>
            ))}

            {/* Empty state */}
            {sprites.length === 0 && (
              <div style={{
                position: 'absolute', inset: 0,
                display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center',
              }}>
                <span style={{ fontSize: 40, opacity: 0.3 }}>🌱</span>
                <p className="italic" style={{ fontSize: 14, color: 'var(--deep-brown-40)', marginTop: 8, textAlign: 'center' }}>
                  Finish a book to plant<br/>your first flower
                </p>
              </div>
            )}
          </div>
        </PaperCard>
      </div>

      {/* Level progress */}
      {nextLevel && (
        <div style={{ padding: '0 16px', marginBottom: 20 }}>
          <PaperCard>
            <div style={{ padding: 16 }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: 8 }}>
                <span className="body-text" style={{ fontSize: 14 }}>Next: {nextLevel.name}</span>
                <span className="body-text" style={{ fontSize: 12, color: 'var(--deep-brown-60)' }}>
                  {garden.totalBooksFinished}/{nextLevel.books} books
                </span>
              </div>
              <div className="progress-bar">
                <div className="progress-bar-fill" style={{ width: `${progressToNext * 100}%` }} />
              </div>
            </div>
          </PaperCard>
        </div>
      )}

      {/* Decorations section */}
      <div style={{ padding: '0 16px', marginBottom: 20 }}>
        <PaperCard>
          <div style={{ padding: 16 }}>
            <h3 className="display" style={{ fontSize: 16, margin: '0 0 12px' }}>Garden Decorations</h3>
            {DECORATIONS.map(d => {
              const unlocked = garden.decorations[d.key];
              return (
                <div key={d.key} style={{
                  display: 'flex', alignItems: 'center', gap: 10,
                  marginBottom: 8, opacity: unlocked ? 1 : 0.5,
                }}>
                  <span style={{ fontSize: 18, width: 28, textAlign: 'center' }}>{d.emoji}</span>
                  <span className="body-text" style={{ fontSize: 14, flex: 1 }}>{d.label}</span>
                  {unlocked ? (
                    <CheckIcon size={16} style={{ color: 'var(--sage)' }} />
                  ) : (
                    <span className="italic" style={{ fontSize: 11, color: 'var(--deep-brown-40)' }}>{d.req}</span>
                  )}
                </div>
              );
            })}
          </div>
        </PaperCard>
      </div>

      {/* Stats */}
      <div style={{ padding: '0 16px' }}>
        <PaperCard>
          <div style={{ display: 'flex', padding: '16px 0' }}>
            <StatItem value={finished.length} label="Flowers" />
            <div style={{ width: 1, background: 'var(--parchment)' }} />
            <StatItem value={reading.length} label="Budding" />
            <div style={{ width: 1, background: 'var(--parchment)' }} />
            <StatItem value={finished.reduce((s, b) => s + b.pageCount, 0)} label="Pages" />
          </div>
        </PaperCard>
      </div>
    </div>
  );
}

function StatItem({ value, label }) {
  return (
    <div style={{ flex: 1, textAlign: 'center' }}>
      <div className="display" style={{ fontSize: 22 }}>{value}</div>
      <div className="italic" style={{ fontSize: 12, color: 'var(--deep-brown-60)' }}>{label}</div>
    </div>
  );
}
