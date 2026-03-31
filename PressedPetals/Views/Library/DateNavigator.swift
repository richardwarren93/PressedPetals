import SwiftUI

/// "March 20, 2026" style date navigator with prev/next arrows.
struct DateNavigator: View {
    @Binding var selectedDate: Date

    private var dateFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f
    }

    var body: some View {
        HStack {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedDate = Calendar.current.date(byAdding: .month, value: -1, to: selectedDate) ?? selectedDate
                }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.olive)
            }

            Spacer()

            Text(dateFormatter.string(from: selectedDate))
                .font(.botanicalBody(16))
                .foregroundStyle(.olive)

            Spacer()

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedDate = Calendar.current.date(byAdding: .month, value: 1, to: selectedDate) ?? selectedDate
                }
            } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.olive)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 8)
    }
}
