import Foundation

struct ChargingEstimate: Equatable {

    let estimatedMinutesRemaining: Int?
    let chargeRatePerMinute: Double

    var etaText: String {

        guard let minutes = estimatedMinutesRemaining else {
            return "--"
        }

        if minutes >= 60 {

            let hours = minutes / 60
            let mins = minutes % 60

            return "\(hours)h \(mins)m"
        }

        return "\(minutes)m"
    }

    var rateText: String {

        String(
            format: "%.2f%%/min",
            chargeRatePerMinute
        )
    }

    static let unavailable =
        ChargingEstimate(
            estimatedMinutesRemaining: nil,
            chargeRatePerMinute: 0
        )
}

