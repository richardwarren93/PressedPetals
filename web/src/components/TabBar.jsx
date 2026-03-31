import { BookIcon, LeafIcon, FlowerIcon, FlameIcon } from './Icons';

const tabs = [
  { id: 'library', label: 'Library', Icon: BookIcon },
  { id: 'garden', label: 'Garden', Icon: LeafIcon },
  { id: 'collection', label: 'Collection', Icon: FlowerIcon },
  { id: 'challenges', label: 'Challenges', Icon: FlameIcon },
];

export default function TabBar({ active, onChange }) {
  return (
    <nav className="tab-bar">
      {tabs.map(({ id, label, Icon }) => (
        <button
          key={id}
          className={`tab-item ${active === id ? 'active' : ''}`}
          onClick={() => onChange(id)}
        >
          <Icon size={22} />
          <span>{label}</span>
        </button>
      ))}
    </nav>
  );
}
