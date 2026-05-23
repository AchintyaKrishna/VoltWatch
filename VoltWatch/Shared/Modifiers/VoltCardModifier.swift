import SwiftUI

// MARK: - VoltCardModifier

/// Applies the VoltWatch card aesthetic: ultra-thin material
/// background + a 1pt gradient border tinted to the given accent color.
struct VoltCardModifier: ViewModifier {

    let accentColor: Color
    var cornerRadius: CGFloat = 20

    func body(content: Content) -> some View {
        content
            .background(cardSurface)
            .shadow(
                color: accentColor.opacity(0.07),
                radius: 18,
                x: 0,
                y: 5
            )
    }

    // MARK: Private

    private var cardSurface: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(.ultraThinMaterial)
            .overlay(borderOverlay)
    }

    private var borderOverlay: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .strokeBorder(
                LinearGradient(
                    colors: [
                        accentColor.opacity(0.35),
                        accentColor.opacity(0.07)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1
            )
    }
}

// MARK: - View Extension

extension View {

    /// Applies the shared VoltWatch card background.
    /// - Parameters:
    ///   - accentColor: The tint used for the border gradient. Defaults to `.secondary`.
    ///   - cornerRadius: Defaults to 20.
    func voltCard(
        accentColor: Color = .secondary,
        cornerRadius: CGFloat = 20
    ) -> some View {
        modifier(VoltCardModifier(accentColor: accentColor, cornerRadius: cornerRadius))
    }
}

// MARK: - SectionLabel

/// Uppercase, tracked, tertiary-weight label used above each card section.
///
/// ```swift
/// SectionLabel("BATTERY STATUS")
/// ```
struct SectionLabel: View {

    private let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .tracking(1.5)
            .foregroundStyle(.tertiary)
    }
}

// MARK: - Preview

#Preview("Card + SectionLabel", traits: .sizeThatFitsLayout) {
    VStack(alignment: .leading, spacing: 12) {
        SectionLabel("STATUS")
        Text("Ultra-thin material card surface with\na gradient accent border.")
            .font(.system(size: 15, design: .rounded))
            .foregroundStyle(.secondary)
    }
    .padding(20)
    .voltCard(accentColor: .green)
    .padding(24)
    .background(Color(.systemGroupedBackground))
}
