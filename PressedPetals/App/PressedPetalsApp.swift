import SwiftUI
import SwiftData

@main
struct PressedPetalsApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
            Book.self,
            ReadingSession.self,
            Flower.self,
            Garden.self,
            Challenge.self,
        ])
    }
}

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var flowers: [Flower]
    @Query private var gardens: [Garden]
    @State private var selectedTab = 0
    @State private var hasSeeded = false

    var body: some View {
        TabView(selection: $selectedTab) {
            LibraryView()
                .tabItem {
                    Label("Library", systemImage: "book.fill")
                }
                .tag(0)

            GardenView()
                .tabItem {
                    Label("Garden", systemImage: "leaf.fill")
                }
                .tag(1)

            CollectionView()
                .tabItem {
                    Label("Collection", systemImage: "camera.macro")
                }
                .tag(2)

            ChallengesView()
                .tabItem {
                    Label("Challenges", systemImage: "flame.fill")
                }
                .tag(3)
        }
        .tint(.terracotta)
        .onAppear {
            seedDataIfNeeded()
            styleTabBar()
        }
    }

    private func seedDataIfNeeded() {
        guard !hasSeeded else { return }
        hasSeeded = true

        // Seed flower catalog if empty
        if flowers.isEmpty {
            for flower in FlowerCatalog.seedFlowers() {
                modelContext.insert(flower)
            }
        }

        // Seed garden if none exists
        if gardens.isEmpty {
            modelContext.insert(Garden())
        }
    }

    private func styleTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color.cream)

        // Unselected
        let normalAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont(name: "Georgia", size: 10) ?? .systemFont(ofSize: 10),
            .foregroundColor: UIColor(Color.deepBrown.opacity(0.4)),
        ]
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = normalAttributes
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor(Color.deepBrown.opacity(0.4))

        // Selected
        let selectedAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont(name: "Georgia", size: 10) ?? .systemFont(ofSize: 10),
            .foregroundColor: UIColor(Color.terracotta),
        ]
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = selectedAttributes
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.terracotta)

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}
