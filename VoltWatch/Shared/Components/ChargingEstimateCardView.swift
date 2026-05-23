import SwiftUI

struct ChargingEstimateCardView: View {

    let estimate: ChargingEstimate

    var body: some View {

        HStack(spacing: 14) {

            Image(
                systemName:
                    "clock.arrow.circlepath"
            )
            .font(.title3)

            VStack(
                alignment: .leading,
                spacing: 4
            ) {

                Text(
                    estimate.etaText
                )
                .font(.headline)

                if estimate.estimatedMinutesRemaining != nil {

                    Text(
                        estimate.rateText
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }

            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(
                cornerRadius: 24
            )
            .fill(
                Color(
                    .secondarySystemBackground
                )
            )
        )
    }
}

// MARK: - Preview

#Preview {

    ChargingEstimateCardView(
        estimate: ChargingEstimate(
            estimatedMinutesRemaining: 40,
            chargeRatePerMinute: 0.5
        )
    )
    .padding()
}
