import SwiftUI

// MARK: - AlertBannerView

struct AlertBannerView: View {

    // MARK: - Input

    let viewState: BatteryViewState
    var onDismiss: () -> Void = {}

    // MARK: - Body

    var body: some View {
        HStack(spacing: 14) {
            alertIcon
            messageStack
            Spacer(minLength: 0)
            dismissButton
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(bannerBackground)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Low battery alert. Battery at \(viewState.percentageText).")
        .accessibilityAddTraits(.isStaticText)
    }

    // MARK: - Sub-views

    private var alertIcon: some View {
        Image(systemName: "battery.25percent")
            .font(.system(size: 22, weight: .bold))
            .foregroundStyle(.red)
            .symbolEffect(.pulse, options: .repeating)
    }

    private var messageStack: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("Battery Low")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(.red)

            Text("Battery is at \(viewState.percentageText) — please charge your device.")
                .font(.system(size: 13, weight: .regular, design: .rounded))
                .foregroundStyle(.red.opacity(0.72))
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var dismissButton: some View {
        Button(action: onDismiss) {
            Image(systemName: "xmark")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.red.opacity(0.65))
                .frame(width: 22, height: 22)
                .background(
                    Circle().fill(.red.opacity(0.11))
                )
        }
        .accessibilityLabel("Dismiss alert")
    }

    private var bannerBackground: some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(.red.opacity(0.08))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(.red.opacity(0.22), lineWidth: 1)
            }
    }
}

// MARK: - Previews

#Preview("Alert Banner", traits: .sizeThatFitsLayout) {
    VStack(spacing: 12) {
        AlertBannerView(viewState: .stubCritical)
        AlertBannerView(viewState: .stubLow)
    }
    .padding(20)
    .background(Color(.systemGroupedBackground))
}
