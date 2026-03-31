import { useState } from 'react';
import { useStore } from '../hooks/useStore';
import PaperCard from '../components/PaperCard';

const RARITY_ORDER = ['common', 'uncommon', 'rare', 'epic', 'legendary'];
const RARITY_COLORS = {
  common: 'var(--sage)',
  uncommon: 'var(--olive)',
  rare: 'var(--terracotta)',
  epic: 'var(--deep-brown)',
  legendary: 'var(--faded-gold)',
};

export default function Collection() {
  const { flowers } = useStore();
  const [selected, setSelected] = useState(null);

  const unlocked = flowers.filter(f => f.unlocked).length;
  const total = flowers.length;
  const progress = total > 0 ? unlocked / total : 0;

  // Group by rarity
  const grouped = RARITY_ORDER.map(rarity => ({
    rarity,
    label: rarity.charAt(0).toUpperCase() + rarity.slice(1),
    items: flowers.filter(f => f.rarity === rarity),
  })).filter(g => g.items.length > 0);

  return (
    <div style={{ paddingBottom: 100 }}>
      <div style={{ textAlign: 'center', padding: '20px 16px 8px' }}>
        <h1 className="display" style={{ fontSize: 22, margin: 0 }}>Collection</h1>
      </div>

      {/* Progress card */}
      <div style={{ padding: '0 16px', marginBottom: 20 }}>
        <PaperCard>
          <div style={{ padding: 16, textAlign: 'center' }}>
            <div className="display" style={{ fontSize: 24 }}>{unlocked} of {total}</div>
            <div className="italic" style={{ fontSize: 14, color: 'var(--deep-brown-60)', marginBottom: 10 }}>
              Botanicals Collected
            </div>
            <div className="progress-bar" style={{ margin: '0 8px' }}>
              <div className="progress-bar-fill" style={{ width: `${progress * 100}%`, background: 'var(--sage)' }} />
            </div>
          </div>
        </PaperCard>
      </div>

      {/* Flower groups */}
      {grouped.map(group => (
        <div key={group.rarity} style={{ marginBottom: 24 }}>
          <div style={{
            display: 'flex', alignItems: 'center', gap: 6,
            padding: '0 16px', marginBottom: 10,
          }}>
            <div style={{
              width: 8, height: 8, borderRadius: 4,
              background: RARITY_COLORS[group.rarity],
            }} />
            <span className="display" style={{ fontSize: 17, flex: 1 }}>{group.label}</span>
            <span className="body-text" style={{ fontSize: 13, color: 'var(--deep-brown-40)' }}>
              {group.items.filter(f => f.unlocked).length}/{group.items.length}
            </span>
          </div>

          <div style={{
            display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: 10,
            padding: '0 16px',
          }}>
            {group.items.map(flower => (
              <PaperCard
                key={flower.id}
                onClick={() => setSelected(flower)}
                style={{
                  cursor: 'pointer',
                  opacity: flower.unlocked ? 1 : 0.5,
                  transition: 'transform 0.15s, box-shadow 0.15s',
                }}
              >
                <div style={{ padding: '14px 4px', textAlign: 'center' }}>
                  <span style={{
                    fontSize: 30,
                    filter: flower.unlocked ? 'none' : 'grayscale(1) opacity(0.3)',
                  }}>
                    {flower.emoji}
                  </span>
                  <p className="body-text" style={{
                    fontSize: 11, margin: '4px 0 0',
                    color: flower.unlocked ? 'var(--olive)' : 'var(--deep-brown-20)',
                    whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis',
                  }}>{flower.name}</p>
                </div>
              </PaperCard>
            ))}
          </div>
        </div>
      ))}

      {/* Detail sheet */}
      {selected && (
        <div className="modal-overlay" onClick={() => setSelected(null)}>
          <div
            className="modal-sheet"
            style={{ maxHeight: '70dvh' }}
            onClick={e => e.stopPropagation()}
          >
            <div className="modal-handle" />
            <div style={{ padding: '16px 24px 32px', textAlign: 'center' }}>
              {/* Flower on paper */}
              <div style={{ display: 'inline-block', marginBottom: 20 }}>
                <PaperCard>
                  <div style={{ padding: 32 }}>
                    <span style={{
                      fontSize: 72,
                      filter: selected.unlocked ? 'none' : 'grayscale(1) opacity(0.3)',
                    }}>{selected.emoji}</span>
                  </div>
                </PaperCard>
              </div>

              <h2 className="display" style={{ fontSize: 26, margin: 0 }}>{selected.name}</h2>
              <p className="italic" style={{ fontSize: 15, color: 'var(--sage)', marginTop: 4 }}>
                {selected.latin}
              </p>

              {/* Rarity badge */}
              <div style={{
                display: 'inline-flex', alignItems: 'center', gap: 6,
                padding: '4px 14px', borderRadius: 999, marginTop: 12,
                background: `${RARITY_COLORS[selected.rarity]}15`,
              }}>
                <div style={{
                  width: 8, height: 8, borderRadius: 4,
                  background: RARITY_COLORS[selected.rarity],
                }} />
                <span className="body-text" style={{ fontSize: 13 }}>
                  {selected.rarity.charAt(0).toUpperCase() + selected.rarity.slice(1)}
                </span>
              </div>

              {/* Earn description */}
              <div style={{ marginTop: 20 }}>
                <p className="body-text" style={{ fontSize: 12, color: 'var(--deep-brown-40)' }}>
                  {selected.unlocked ? 'Earned by' : 'How to earn'}
                </p>
                <p className="body-text" style={{ fontSize: 15, marginTop: 4 }}>{selected.desc}</p>
              </div>

              {selected.unlocked && selected.dateUnlocked && (
                <p className="italic" style={{ fontSize: 13, color: 'var(--deep-brown-40)', marginTop: 12 }}>
                  Collected on {new Date(selected.dateUnlocked).toLocaleDateString('en-US', {
                    month: 'long', day: 'numeric', year: 'numeric',
                  })}
                </p>
              )}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
