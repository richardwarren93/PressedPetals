import { useStore } from '../hooks/useStore';
import { getStreak, generateChallenges } from '../services/store';
import PaperCard from '../components/PaperCard';
import { LeafIcon, FlameIcon, SnowflakeIcon, SparklesIcon, CheckIcon, FlowerIcon } from '../components/Icons';

export default function Challenges() {
  const { challenges, sessions } = useStore();
  const streak = getStreak();

  const active = challenges.filter(c => !c.completed && new Date(c.end) > new Date());
  const completed = challenges.filter(c => c.completed);

  const streakMessage = streak <= 0
    ? null
    : streak <= 6 ? 'Keep going! 7-day streak earns a Poppy'
    : streak <= 13 ? 'Amazing! Next milestone: 14 days'
    : streak <= 29 ? 'On fire! 30-day streak earns a Peony'
    : streak <= 59 ? 'Incredible dedication!'
    : streak <= 99 ? 'Almost legendary! 100 days for Cherry Blossom'
    : 'Legendary reader!';

  return (
    <div style={{ paddingBottom: 100 }}>
      <div style={{ textAlign: 'center', padding: '20px 16px 8px' }}>
        <h1 className="display" style={{ fontSize: 22, margin: 0 }}>Challenges</h1>
      </div>

      {/* Streak banner */}
      <div style={{ padding: '0 16px', marginBottom: 16 }}>
        <PaperCard>
          <div style={{ display: 'flex', alignItems: 'center', gap: 14, padding: 16 }}>
            {/* Streak icon */}
            <div style={{
              width: 56, height: 56, borderRadius: 28,
              background: 'rgba(139,154,107,0.12)',
              display: 'flex', alignItems: 'center', justifyContent: 'center',
            }}>
              {streak >= 30 ? (
                <FlameIcon size={28} style={{ color: 'var(--terracotta)', animation: 'gentlePulse 2s ease infinite' }} />
              ) : (
                <LeafIcon size={28} style={{ color: 'var(--sage)', animation: streak > 0 ? 'gentlePulse 2s ease infinite' : 'none' }} />
              )}
            </div>

            <div style={{ flex: 1 }}>
              {streak > 0 ? (
                <>
                  <div className="display" style={{ fontSize: 20 }}>{streak} Day Streak</div>
                  <div className="italic" style={{ fontSize: 13, color: 'var(--deep-brown-60)', marginTop: 2 }}>
                    {streakMessage}
                  </div>
                  {/* Milestone dots */}
                  <div style={{ display: 'flex', alignItems: 'center', gap: 4, marginTop: 8 }}>
                    {[7, 14, 30, 60, 100].map(m => (
                      <div key={m} style={{
                        width: 8, height: 8, borderRadius: 4,
                        background: streak >= m ? 'var(--sage)' : 'var(--parchment)',
                        border: '0.5px solid rgba(139,154,107,0.3)',
                      }} />
                    ))}
                    <span style={{ fontSize: 9, color: 'var(--deep-brown-40)', marginLeft: 2 }}>→ 100</span>
                  </div>
                </>
              ) : (
                <>
                  <div className="body-text" style={{ fontSize: 15 }}>No active streak</div>
                  <div className="italic" style={{ fontSize: 13, color: 'var(--deep-brown-60)', marginTop: 2 }}>
                    Read today to start a new streak!
                  </div>
                </>
              )}
            </div>
          </div>
        </PaperCard>
      </div>

      {/* Streak freeze */}
      <div style={{ padding: '0 16px', marginBottom: 20 }}>
        <PaperCard>
          <div style={{ display: 'flex', alignItems: 'center', gap: 10, padding: 12 }}>
            <SnowflakeIcon size={16} style={{ color: 'var(--sage)' }} />
            <div style={{ flex: 1 }}>
              <div className="body-text" style={{ fontSize: 13 }}>Streak Freeze Available</div>
              <div className="italic" style={{ fontSize: 11, color: 'var(--deep-brown-40)' }}>
                Protects your streak for 1 missed day
              </div>
            </div>
            <span style={{ fontSize: 18 }}>🛡️</span>
          </div>
        </PaperCard>
      </div>

      {/* Active challenges */}
      {active.length > 0 && (
        <>
          <SectionHeader title="Active Challenges" />
          {active.map(ch => (
            <ChallengeCard key={ch.id} challenge={ch} />
          ))}
        </>
      )}

      {/* Completed */}
      {completed.length > 0 && (
        <>
          <SectionHeader title="Completed" />
          {completed.slice(0, 5).map(ch => (
            <div key={ch.id} style={{
              display: 'flex', alignItems: 'center', gap: 10,
              padding: '8px 16px',
            }}>
              <CheckIcon size={16} style={{ color: 'var(--sage)' }} />
              <span className="body-text" style={{ fontSize: 14, flex: 1 }}>{ch.title}</span>
              {ch.flower && (
                <span className="italic" style={{ fontSize: 11, color: 'var(--terracotta)', display: 'flex', alignItems: 'center', gap: 3 }}>
                  <FlowerIcon size={12} /> {ch.flower}
                </span>
              )}
            </div>
          ))}
        </>
      )}

      {/* Generate button */}
      {active.length === 0 && (
        <div style={{ textAlign: 'center', padding: '32px 16px' }}>
          <SparklesIcon size={36} style={{ color: 'var(--sage)', opacity: 0.4 }} />
          <p className="body-text" style={{ fontSize: 15, color: 'var(--deep-brown-60)', marginTop: 8 }}>
            Ready for new challenges?
          </p>
          <button className="btn btn-primary" style={{ marginTop: 12 }} onClick={generateChallenges}>
            <SparklesIcon size={16} /> Generate Challenges
          </button>
        </div>
      )}
    </div>
  );
}

function SectionHeader({ title }) {
  return (
    <div style={{ padding: '12px 16px 8px' }}>
      <h2 className="display" style={{ fontSize: 17, margin: 0 }}>{title}</h2>
    </div>
  );
}

function ChallengeCard({ challenge }) {
  const daysLeft = Math.max(0, Math.ceil((new Date(challenge.end) - new Date()) / 86400000));
  const progress = challenge.target > 0 ? Math.min(1, challenge.current / challenge.target) : 0;

  return (
    <div style={{ padding: '0 16px', marginBottom: 12 }}>
      <PaperCard>
        <div style={{ padding: 16 }}>
          {/* Type badge + days left */}
          <div style={{ display: 'flex', alignItems: 'center', marginBottom: 8 }}>
            <span className="badge" style={{
              background: challenge.type === 'weekly' ? 'var(--sage)' : 'var(--terracotta)',
              color: 'var(--cream)', fontSize: 11,
            }}>
              {challenge.type === 'weekly' ? 'Weekly' : 'Monthly'}
            </span>
            <span style={{ flex: 1 }} />
            <span className="italic" style={{ fontSize: 12, color: 'var(--deep-brown-40)' }}>
              {daysLeft}d left
            </span>
          </div>

          <h3 className="display" style={{ fontSize: 17, margin: '0 0 4px' }}>{challenge.title}</h3>
          <p className="body-text" style={{ fontSize: 13, color: 'var(--deep-brown-60)', margin: '0 0 10px' }}>
            {challenge.desc}
          </p>

          {/* Progress bar */}
          <div className="progress-bar">
            <div className="progress-bar-fill" style={{ width: `${progress * 100}%` }} />
          </div>

          <div style={{ display: 'flex', alignItems: 'center', marginTop: 8 }}>
            <span className="body-text" style={{ fontSize: 12 }}>{challenge.current}/{challenge.target}</span>
            <span style={{ flex: 1 }} />
            {challenge.flower && (
              <span className="italic" style={{ fontSize: 12, color: 'var(--terracotta)', display: 'flex', alignItems: 'center', gap: 3 }}>
                <FlowerIcon size={12} /> {challenge.flower}
              </span>
            )}
          </div>
        </div>
      </PaperCard>
    </div>
  );
}
