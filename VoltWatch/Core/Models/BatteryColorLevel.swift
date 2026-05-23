enum BatteryColorLevel: Equatable, Hashable, Sendable {
    case high
    case medium
    case low
    case unknown

    // MARK: - Thresholds (single source of truth)

    enum Thresholds {
        /// Anything above this value is `.high`.
        static let high: Int = 50
        /// Anything above this value (and ≤ high) is `.medium`.
        static let medium: Int = 20
        // Anything ≤ medium is `.low`.
    }

    // MARK: - Init

    /// Derives the level from a battery percentage.
    /// - Parameter percentage: `nil` maps to `.unknown`.
    init(percentage: Int?) {
        guard let pct = percentage, pct >= 0 else {
            self = .unknown
            return
        }
        switch pct {
        case (Thresholds.high + 1)...100: self = .high
        case (Thresholds.medium + 1)...Thresholds.high: self = .medium
        default: self = .low
        }
    }

    // MARK: - Presentation (no SwiftUI)

    var accessibilityLabel: String {
        switch self {
        case .high:    return "Good battery level"
        case .medium:  return "Medium battery level"
        case .low:     return "Low battery level"
        case .unknown: return "Battery level unknown"
        }
    }

    var displayLabel: String {
        switch self {
        case .high:    return "Good"
        case .medium:  return "Medium"
        case .low:     return "Low"
        case .unknown: return "Unknown"
        }
    }
}
