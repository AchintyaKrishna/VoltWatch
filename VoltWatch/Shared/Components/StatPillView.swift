import SwiftUI

// MARK: - StatPillView

struct StatPillView: View {

    // MARK: - Input

    let systemImage: String
    let label: String
    var accentColor: Color = .secondary

    // MARK: - Body

    var body: some View {
        VStack(spacing: 8) {
            iconBadge
            labelText
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Sub-views

    private var iconBadge: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(accentColor.opacity(0.13))
                .frame(width: 42, height: 42)

            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(accentColor)
                .symbolRenderingMode(.hierarchical)
        }
    }

    private var labelText: some View {
        Text(label)
            .font(.system(size: 11, weight: .medium, design: .rounded))
            .foregroundStyle(.secondary)
            .lineLimit(2)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.75)
    }
}

// MARK: - Preview

#Preview("Stat Pills", traits: .sizeThatFitsLayout) {
    HStack(spacing: 12) {
        StatPillView(
            systemImage: "battery.100percent.bolt",
            label: "Charging",
            accentColor: .green
        )
        StatPillView(
            systemImage: "checkmark.shield.fill",
            label: "Good",
            accentColor: .green
        )
        StatPillView(
            systemImage: "clock.arrow.circlepath",
            label: "just now",
            accentColor: .secondary
        )
    }
    .padding(20)
    .background(Color(.systemGroupedBackground))
}
