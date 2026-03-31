import { useState } from 'react';
import TabBar from './components/TabBar';
import Library from './pages/Library';
import BookSearch from './pages/BookSearch';
import BookDetail from './pages/BookDetail';
import Garden from './pages/Garden';
import Collection from './pages/Collection';
import Challenges from './pages/Challenges';

export default function App() {
  const [tab, setTab] = useState('library');
  const [showSearch, setShowSearch] = useState(false);
  const [selectedBookId, setSelectedBookId] = useState(null);

  const handleSelectBook = (id) => {
    setSelectedBookId(id);
  };

  const handleBackFromDetail = () => {
    setSelectedBookId(null);
  };

  return (
    <>
      {/* Pages */}
      <main style={{ minHeight: '100dvh' }}>
        {tab === 'library' && !selectedBookId && (
          <Library
            onOpenSearch={() => setShowSearch(true)}
            onSelectBook={handleSelectBook}
          />
        )}

        {tab === 'library' && selectedBookId && (
          <BookDetail bookId={selectedBookId} onBack={handleBackFromDetail} />
        )}

        {tab === 'garden' && <Garden />}
        {tab === 'collection' && <Collection />}
        {tab === 'challenges' && <Challenges />}
      </main>

      {/* Tab bar */}
      <TabBar
        active={tab}
        onChange={(t) => {
          setSelectedBookId(null);
          setTab(t);
        }}
      />

      {/* Search modal */}
      {showSearch && <BookSearch onClose={() => setShowSearch(false)} />}
    </>
  );
}
