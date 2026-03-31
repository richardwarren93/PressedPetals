// Using Open Library API — free, no API key, no rate limits
const SEARCH_URL = 'https://openlibrary.org/search.json';

export async function searchBooks(query) {
  if (!query.trim()) return [];
  const encoded = encodeURIComponent(query);

  let res;
  try {
    res = await fetch(`${SEARCH_URL}?q=${encoded}&limit=15&fields=key,title,author_name,cover_i,number_of_pages_median,isbn,first_sentence,first_publish_year`);
  } catch {
    throw new Error('Network error — check your internet connection');
  }

  if (!res.ok) throw new Error(`Search error (${res.status})`);

  const data = await res.json();
  if (!data.docs || data.docs.length === 0) return [];

  return data.docs.map(doc => {
    const coverId = doc.cover_i;
    const coverURL = coverId
      ? `https://covers.openlibrary.org/b/id/${coverId}-M.jpg`
      : null;

    return {
      googleId: doc.key,
      title: doc.title || 'Untitled',
      author: doc.author_name?.join(', ') || 'Unknown Author',
      coverURL,
      pageCount: doc.number_of_pages_median || 0,
      isbn: doc.isbn?.[0] || null,
      description: doc.first_sentence?.[0] || null,
    };
  });
}
