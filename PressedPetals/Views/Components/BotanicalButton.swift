import SwiftUI

/// A button styled as a botanical label with terracotta or sage coloring.
struct BotanicalButton: View {
    let title: String
    let icon: String?
    let style: ButtonVariant
    let action: () -> Void

    enum ButtonVariant {
        case primary   // Terracotta fill
        case secondary // Sage outline
        case ghost     // Text only
    }

    init(_ title: String, icon: String? = nil, style: ButtonVariant = .primary, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.style = style
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .medium))
                }
                Text(title)
                    .font(.botanicalBody(15))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .foregroundStyle(foregroundColor)
            .background(background)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .strokeBorder(borderColor, lineWidth: style == .secondary ? 1.5 : 0)
            )
        }
        .buttonStyle(.plain)
    }

    private var foregroundColor: Color {
        switch style {
        case .primary: .cream
        case .secondary: .sage
        case .ghost: .terracotta
        }
    }

    @ViewBuilder
    private var background: some View {
        switch style {
        case .primary: Capsule().fill(Color.terracotta)
        case .secondary, .ghost: Capsule().fill(Color.clear)
        }
    }

    private var borderColor: Color {
        switch style {
        case .secondary: .sage
        default: .clear
        }
    }
}
