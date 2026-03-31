import SwiftUI

/// Circular reading progress ring with botanical leaf motif.
struct ReadingProgressView: View {
    let progress: Double
    let currentPage: Int
    let totalPages: Int

    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(Color.parchment, lineWidth: 6)

            // Progress ring
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    AngularGradient(
                        colors: [.sage, .terracotta],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 6, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.5), value: progress)

            // Center content
            VStack(spacing: 2) {
                Text("\(Int(progress * 100))%")
                    .font(.botanicalDisplay(20))
                    .foregroundStyle(.olive)

                if totalPages > 0 {
                    Text("\(currentPage)/\(totalPages)")
                        .font(.botanicalBody(10))
                        .foregroundStyle(.deepBrown.opacity(0.6))
                }
            }
        }
        .frame(width: 90, height: 90)
    }
}
