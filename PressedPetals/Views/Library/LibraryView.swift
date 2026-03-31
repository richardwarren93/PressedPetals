import SwiftUI
import SwiftData

struct LibraryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Book.dateAdded, order: .reverse) private var allBooks: [Book]
    @State private var selectedDate = Date()
    @State private var showingAddBook = false
    @State private var selectedBook: Book?

    private var booksForMonth: [Book] {
        let calendar = Calendar.current
        return allBooks.filter { book in
            calendar.isDate(book.dateAdded, equalTo: selectedDate, toGranularity: .month)
        }
    }

    private var streakCount: Int {
        StreakTracker.currentStreak(from: allBooks.flatMap(\.readingSessions))
    }

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    // Header
                    headerView

                    // Date navigator
                    DateNavigator(selectedDate: $selectedDate)
                        .padding(.bottom, 8)

                    // Streak banner
                    if streakCount > 0 {
                        streakBanner
                            .padding(.horizontal, 16)
                            .padding(.bottom, 12)
                    }

                    // Books grid
                    if booksForMonth.isEmpty {
                        emptyState
                    } else {
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(booksForMonth) { book in
                                BookCardView(book: book)
                                    .onTapGesture {
                                        selectedBook = book
                                    }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.bottom, 100)
            }
            .parchmentBackground()
            .navigationDestination(item: $selectedBook) { book in
                BookDetailView(book: book)
            }
            .sheet(isPresented: $showingAddBook) {
                BookSearchView()
            }
        }
    }

    private var headerView: some View {
        HStack {
            // Flower icon
            Image(systemName: "camera.macro")
                .font(.system(size: 24))
                .foregroundStyle(.sage)

            Spacer()

            Text("Pressed Petals")
                .font(.botanicalDisplay(28))
                .foregroundStyle(.olive)

            Spacer()

            // Add button
            Button {
                showingAddBook = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(.olive)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private var streakBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "leaf.fill")
                .foregroundStyle(.sage)
                .font(.system(size: 14))

            Text("\(streakCount) day streak!")
                .font(.botanicalBody(14))
                .foregroundStyle(.olive)

            Spacer()

            Text("Keep reading")
                .font(.botanicalItalic(12))
                .foregroundStyle(.deepBrown.opacity(0.6))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            Capsule()
                .fill(Color.sage.opacity(0.12))
        )
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "book.closed")
                .font(.system(size: 48))
                .foregroundStyle(.sage.opacity(0.4))

            Text("No books this month")
                .font(.botanicalBody(16))
                .foregroundStyle(.olive.opacity(0.6))

            BotanicalButton("Add a Book", icon: "plus", style: .secondary) {
                showingAddBook = true
            }
        }
        .padding(.top, 80)
    }
}
