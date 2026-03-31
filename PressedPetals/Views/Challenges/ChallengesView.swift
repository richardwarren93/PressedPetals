import SwiftUI
import SwiftData

struct ChallengesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var challenges: [Challenge]
    @Query private var sessions: [ReadingSession]

    private var streak: Int {
        StreakTracker.currentStreak(from: sessions)
    }

    private var activeChallenges: [Challenge] {
        challenges.filter(\.isActive)
    }

    private var completedChallenges: [Challenge] {
        challenges.filter(\.isCompleted)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Streak banner
                    if streak > 0 {
                        StreakBanner(streakCount: streak)
                            .padding(.horizontal, 16)
                    } else {
                        noStreakCard
                            .padding(.horizontal, 16)
                    }

                    // Streak freeze
                    if StreakTracker.canUseStreakFreeze() {
                        freezeCard
                            .padding(.horizontal, 16)
                    }

                    // Active challenges
                    if !activeChallenges.isEmpty {
                        sectionHeader("Active Challenges")

                        ForEach(activeChallenges) { challenge in
                            challengeCard(challenge)
                                .padding(.horizontal, 16)
                        }
                    }

                    // Completed challenges
                    if !completedChallenges.isEmpty {
                        sectionHeader("Completed")

                        ForEach(completedChallenges.prefix(5)) { challenge in
                            completedCard(challenge)
                                .padding(.horizontal, 16)
                        }
                    }

                    // Generate challenges if needed
                    if activeChallenges.isEmpty {
                        generateChallengesButton
                            .padding(.horizontal, 16)
                    }
                }
                .padding(.bottom, 100)
            }
            .parchmentBackground()
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Challenges")
                        .font(.botanicalDisplay(22))
                        .foregroundStyle(.olive)
                }
            }
        }
    }

    private var noStreakCard: some View {
        PaperCard {
            HStack(spacing: 12) {
                Image(systemName: "leaf")
                    .font(.system(size: 24))
                    .foregroundStyle(.sage.opacity(0.4))

                VStack(alignment: .leading, spacing: 2) {
                    Text("No active streak")
                        .font(.botanicalBody(15))
                        .foregroundStyle(.olive)
                    Text("Read today to start a new streak!")
                        .font(.botanicalItalic(13))
                        .foregroundStyle(.deepBrown.opacity(0.6))
                }

                Spacer()
            }
            .padding(16)
        }
    }

    private var freezeCard: some View {
        PaperCard {
            HStack(spacing: 10) {
                Image(systemName: "snowflake")
                    .font(.system(size: 16))
                    .foregroundStyle(.sage)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Streak Freeze Available")
                        .font(.botanicalBody(13))
                        .foregroundStyle(.olive)
                    Text("Protects your streak for 1 missed day")
                        .font(.botanicalItalic(11))
                        .foregroundStyle(.deepBrown.opacity(0.5))
                }

                Spacer()

                Image(systemName: "shield.fill")
                    .foregroundStyle(.sage.opacity(0.5))
            }
            .padding(12)
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        HStack {
            Text(title)
                .font(.botanicalDisplay(18))
                .foregroundStyle(.olive)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private func challengeCard(_ challenge: Challenge) -> some View {
        PaperCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    // Type badge
                    Text(challenge.type == .weekly ? "Weekly" : "Monthly")
                        .font(.botanicalBody(11))
                        .foregroundStyle(.cream)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 3)
                        .background(
                            Capsule().fill(challenge.type == .weekly ? Color.sage : Color.terracotta)
                        )

                    Spacer()

                    Text("\(challenge.daysRemaining)d left")
                        .font(.botanicalItalic(12))
                        .foregroundStyle(.deepBrown.opacity(0.5))
                }

                Text(challenge.title)
                    .font(.botanicalDisplay(18))
                    .foregroundStyle(.olive)

                Text(challenge.challengeDescription)
                    .font(.botanicalBody(13))
                    .foregroundStyle(.deepBrown.opacity(0.7))

                // Vine progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.parchment)
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [.sage, .terracotta],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * challenge.progress)
                            .animation(.easeInOut, value: challenge.progress)
                    }
                }
                .frame(height: 8)

                HStack {
                    Text("\(challenge.currentValue)/\(challenge.targetValue)")
                        .font(.botanicalBody(12))
                        .foregroundStyle(.olive)

                    Spacer()

                    if let reward = challenge.flowerRewardName {
                        HStack(spacing: 4) {
                            Image(systemName: "camera.macro")
                                .font(.system(size: 10))
                            Text(reward)
                                .font(.botanicalItalic(12))
                        }
                        .foregroundStyle(.terracotta)
                    }
                }
            }
            .padding(16)
        }
    }

    private func completedCard(_ challenge: Challenge) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.sage)

            Text(challenge.title)
                .font(.botanicalBody(14))
                .foregroundStyle(.olive)

            Spacer()

            if let reward = challenge.flowerRewardName {
                HStack(spacing: 4) {
                    Image(systemName: "camera.macro")
                        .font(.system(size: 10))
                    Text(reward)
                        .font(.botanicalItalic(11))
                }
                .foregroundStyle(.terracotta.opacity(0.7))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private var generateChallengesButton: some View {
        VStack(spacing: 12) {
            Image(systemName: "sparkles")
                .font(.system(size: 32))
                .foregroundStyle(.sage.opacity(0.4))

            Text("Ready for new challenges?")
                .font(.botanicalBody(15))
                .foregroundStyle(.olive.opacity(0.6))

            BotanicalButton("Generate Challenges", icon: "wand.and.stars") {
                generateNewChallenges()
            }
        }
        .padding(.top, 20)
    }

    private func generateNewChallenges() {
        let weekly = ChallengeGenerator.weeklyChallenge()
        let monthly = ChallengeGenerator.monthlyChallenge()
        modelContext.insert(weekly)
        modelContext.insert(monthly)
    }
}
