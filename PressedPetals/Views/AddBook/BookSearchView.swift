import SwiftUI
import SwiftData

struct BookSearchView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var results: [GoogleBookResult] = []
    @State private var isSearching = false
    @State private var errorMessage: String?
    @State private var addedBookTitle: String?
    @State private var searchTask: Task<Void, Never>?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search field
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.sage)
                    TextField("Search books...", text: $searchText)
                        .font(.botanicalBody(16))
                        .foregroundStyle(.olive)
                        .textInputAutocapitalization(.words)
                        .onSubmit { performSearch() }
                        .onChange(of: searchText) { _, newValue in
                            debounceSearch(newValue)
                        }

                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                            results = []
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.deepBrown.opacity(0.4))
                        }
                    }
                }
                .padding(12)
                .background(Color.cream)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal, 16)
                .padding(.top, 12)

                // Results
                if isSearching {
                    Spacer()
                    ProgressView()
                        .tint(.sage)
                    Text("Searching...")
                        .font(.botanicalItalic(14))
                        .foregroundStyle(.deepBrown.opacity(0.6))
                        .padding(.top, 8)
                    Spacer()
                } else if let error = errorMessage {
                    Spacer()
                    Text(error)
                        .font(.botanicalBody(14))
                        .foregroundStyle(.terracotta)
                        .multilineTextAlignment(.center)
                        .padding()
                    Spacer()
                } else if results.isEmpty && !searchText.isEmpty {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 32))
                            .foregroundStyle(.sage.opacity(0.4))
                        Text("No books found")
                            .font(.botanicalBody(16))
                            .foregroundStyle(.olive.opacity(0.6))
                    }
                    Spacer()
                } else if results.isEmpty {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "book.closed.fill")
                            .font(.system(size: 40))
                            .foregroundStyle(.sage.opacity(0.3))
                        Text("Search for a book to add")
                            .font(.botanicalBody(16))
                            .foregroundStyle(.olive.opacity(0.5))
                        Text("by title, author, or ISBN")
                            .font(.botanicalItalic(13))
                            .foregroundStyle(.deepBrown.opacity(0.4))
                    }
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(results) { result in
                                BookSearchResultRow(result: result)
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        addBook(from: result)
                                    }

                                Divider()
                                    .foregroundStyle(.parchment)
                                    .padding(.leading, 76)
                            }
                        }
                        .padding(.top, 8)
                    }
                }
            }
            .parchmentBackground()
            .navigationTitle("Add Book")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .font(.botanicalBody(16))
                        .foregroundStyle(.terracotta)
                }
            }
            .overlay {
                // "Added" confirmation toast
                if let title = addedBookTitle {
                    VStack {
                        Spacer()
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.sage)
                            Text("Added \"\(title)\"")
                                .font(.botanicalBody(14))
                                .foregroundStyle(.olive)
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(
                            Capsule()
                                .fill(Color.cream)
                                .shadow(color: .deepBrown.opacity(0.15), radius: 8)
                        )
                        .padding(.bottom, 24)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
    }

    private func debounceSearch(_ query: String) {
        searchTask?.cancel()
        guard !query.isEmpty else {
            results = []
            return
        }
        searchTask = Task {
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled else { return }
            await performSearchAsync(query)
        }
    }

    private func performSearch() {
        Task { await performSearchAsync(searchText) }
    }

    private func performSearchAsync(_ query: String) async {
        guard !query.isEmpty else { return }
        isSearching = true
        errorMessage = nil
        do {
            results = try await GoogleBooksService.shared.search(query: query)
        } catch {
            errorMessage = error.localizedDescription
        }
        isSearching = false
    }

    private func addBook(from result: GoogleBookResult) {
        let book = Book(
            title: result.title,
            author: result.authors,
            coverURL: result.coverURL,
            isbn: result.isbn,
            pageCount: result.pageCount,
            bookDescription: result.description
        )
        modelContext.insert(book)

        withAnimation(.spring(duration: 0.3)) {
            addedBookTitle = result.title
        }
        // Remove toast after 2 seconds
        Task {
            try? await Task.sleep(for: .seconds(2))
            withAnimation { addedBookTitle = nil }
        }
    }
}
