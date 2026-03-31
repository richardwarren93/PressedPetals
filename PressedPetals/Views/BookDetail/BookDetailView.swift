import SwiftUI
import SwiftData

struct BookDetailView: View {
    @Bindable var book: Book
    @Environment(\.modelContext) private var modelContext
    @State private var showingLogSession = false
    @State private var showingStatusPicker = false
    @State private var pagesToLog = ""

    private var dateFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateFormat = "MMMM d, h:mma"
        return f
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Book cover on paper card
                PaperCard {
                    VStack(spacing: 0) {
                        if let coverURL = book.coverURL, let url = URL(string: coverURL) {
                            AsyncImage(url: url) { phase in
                                switch phase {
                                case .success(let image):
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .frame(maxHeight: 300)
                                case .failure:
                                    coverPlaceholder
                                case .empty:
                                    ProgressView()
                                        .frame(height: 200)
                                @unknown default:
                                    coverPlaceholder
                                }
                            }
                        } else {
                            coverPlaceholder
                        }
                    }
                    .padding(16)
                }
                .padding(.horizontal, 40)

                // Title and author
                VStack(spacing: 6) {
                    Text(book.title)
                        .font(.botanicalDisplay(26))
                        .foregroundStyle(.olive)
                        .multilineTextAlignment(.center)

                    Text(book.author)
                        .font(.botanicalItalic(16))
                        .foregroundStyle(.deepBrown.opacity(0.7))
                }

                // "Pressed on" date
                VStack(spacing: 2) {
                    Text("Pressed on")
                        .font(.botanicalBody(13))
                        .foregroundStyle(.deepBrown.opacity(0.5))
                    Text(dateFormatter.string(from: book.dateAdded))
                        .font(.botanicalBody(14))
                        .foregroundStyle(.olive)
                }

                // Status pill
                Button {
                    showingStatusPicker = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: book.status.icon)
                            .font(.system(size: 12))
                        Text(book.status.rawValue)
                            .font(.botanicalBody(14))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .foregroundStyle(.cream)
                    .background(Capsule().fill(statusColor))
                }

                // Progress section (if reading or finished)
                if book.status != .wantToRead {
                    PaperCard {
                        HStack(spacing: 20) {
                            ReadingProgressView(
                                progress: book.progress,
                                currentPage: book.currentPage,
                                totalPages: book.pageCount
                            )

                            VStack(alignment: .leading, spacing: 8) {
                                if book.pageCount > 0 {
                                    Text("\(book.pageCount - book.currentPage) pages left")
                                        .font(.botanicalBody(14))
                                        .foregroundStyle(.olive)
                                }

                                Text("\(book.readingSessions.count) sessions")
                                    .font(.botanicalBody(13))
                                    .foregroundStyle(.deepBrown.opacity(0.6))

                                let totalPages = book.readingSessions.reduce(0) { $0 + $1.pagesRead }
                                Text("\(totalPages) pages read")
                                    .font(.botanicalBody(13))
                                    .foregroundStyle(.deepBrown.opacity(0.6))
                            }

                            Spacer()
                        }
                        .padding(20)
                    }
                    .padding(.horizontal, 16)
                }

                // Log reading button
                if book.status == .reading {
                    BotanicalButton("Log Reading", icon: "book.fill") {
                        showingLogSession = true
                    }
                }

                // Description
                if let description = book.bookDescription, !description.isEmpty {
                    PaperCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("About")
                                .font(.botanicalDisplay(18))
                                .foregroundStyle(.olive)
                            Text(description)
                                .font(.botanicalBody(14))
                                .foregroundStyle(.deepBrown.opacity(0.8))
                                .lineLimit(8)
                        }
                        .padding(16)
                    }
                    .padding(.horizontal, 16)
                }

                // Recent sessions
                if !book.readingSessions.isEmpty {
                    PaperCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Reading Log")
                                .font(.botanicalDisplay(18))
                                .foregroundStyle(.olive)

                            ForEach(book.readingSessions.sorted(by: { $0.date > $1.date }).prefix(5), id: \.date) { session in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(session.date, style: .date)
                                            .font(.botanicalBody(13))
                                            .foregroundStyle(.olive)
                                        if let duration = session.durationFormatted {
                                            Text(duration)
                                                .font(.botanicalItalic(11))
                                                .foregroundStyle(.deepBrown.opacity(0.5))
                                        }
                                    }
                                    Spacer()
                                    Text("+\(session.pagesRead) pages")
                                        .font(.botanicalBody(13))
                                        .foregroundStyle(.sage)
                                }
                            }
                        }
                        .padding(16)
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.bottom, 100)
        }
        .parchmentBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(book.title)
                    .font(.botanicalDisplay(18))
                    .foregroundStyle(.olive)
                    .lineLimit(1)
            }
        }
        .confirmationDialog("Reading Status", isPresented: $showingStatusPicker) {
            ForEach(ReadingStatus.allCases, id: \.self) { status in
                Button(status.rawValue) {
                    updateStatus(to: status)
                }
            }
        }
        .alert("Log Reading Session", isPresented: $showingLogSession) {
            TextField("Pages read", text: $pagesToLog)
                .keyboardType(.numberPad)
            Button("Log") {
                logSession()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("How many pages did you read?")
        }
    }

    private var statusColor: Color {
        switch book.status {
        case .wantToRead: .fadedGold
        case .reading: .sage
        case .finished: .terracotta
        }
    }

    private var coverPlaceholder: some View {
        VStack(spacing: 12) {
            Image(systemName: "book.closed.fill")
                .font(.system(size: 48))
                .foregroundStyle(.sage.opacity(0.3))
            Text(book.title)
                .font(.botanicalItalic(14))
                .foregroundStyle(.olive.opacity(0.5))
                .multilineTextAlignment(.center)
        }
        .frame(height: 200)
        .frame(maxWidth: .infinity)
    }

    private func updateStatus(to status: ReadingStatus) {
        book.status = status
        switch status {
        case .reading:
            if book.dateStarted == nil { book.dateStarted = Date() }
        case .finished:
            book.dateFinished = Date()
            book.currentPage = book.pageCount
        case .wantToRead:
            break
        }
    }

    private func logSession() {
        guard let pages = Int(pagesToLog), pages > 0 else { return }
        let session = ReadingSession(book: book, pagesRead: pages)
        modelContext.insert(session)
        book.currentPage = min(book.currentPage + pages, book.pageCount)

        if book.currentPage >= book.pageCount && book.pageCount > 0 {
            book.status = .finished
            book.dateFinished = Date()
        }

        pagesToLog = ""
    }
}
