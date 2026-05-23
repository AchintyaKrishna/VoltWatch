import UIKit

// MARK: - BatteryState

enum BatteryState: String, Equatable, Hashable, Sendable, CaseIterable {

    case unknown
    case unplugged
    case charging
    case full

    init(_ deviceState: UIDevice.BatteryState) {

        switch deviceState {

        case .unknown:
            self = .unknown

        case .unplugged:
            self = .unplugged

        case .charging:
            self = .charging

        case .full:
            self = .full

        @unknown default:
            self = .unknown
        }
    }

    var displayName: String {

        switch self {

        case .unknown:
            return "Unknown"

        case .unplugged:
            return "Unplugged"

        case .charging:
            return "Charging"

        case .full:
            return "Full"
        }
    }

    var systemImageName: String {

        switch self {

        case .unknown:
            return "battery.0percent"

        case .unplugged:
            return "battery.75percent"

        case .charging:
            return "battery.100percent.bolt"

        case .full:
            return "battery.100percent"
        }
    }

    var isPluggedIn: Bool {

        self == .charging || self == .full
    }
}

// MARK: - BatterySnapshot

struct BatterySnapshot:
    Equatable,
    Hashable,
    Sendable {

    // MARK: Stored Properties

    /// Battery percentage in 0...100 format
    let level: Float

    let state: BatteryState

    let timestamp: Date

    // MARK: Percentage

    var percentage: Int {

        Int(level)
    }

    var percentageString: String {

        "\(percentage)%"
    }

    // MARK: Gauge Progress

    /// Converts 0...100 → 0...1
    var normalizedLevel: Double {

        Double(level / 100.0)
    }

    // MARK: State Flags

    var isCharging: Bool {

        state.isPluggedIn
    }

    var isUnknown: Bool {

        state == .unknown
    }

    var isLow: Bool {

        percentage <= 20
    }

    var isCritical: Bool {

        percentage <= 10
    }

    // MARK: Alert Logic

    func breaches(
        threshold: Int
    ) -> Bool {

        percentage <= threshold
        && !isCharging
    }
}

// MARK: - Static Factories

extension BatterySnapshot {

    static let unknown =
        BatterySnapshot(
            level: 0,
            state: .unknown,
            timestamp: .now
        )

    static func stub(
        level: Float = 72,
        state: BatteryState = .unplugged,
        hoursAgo: Double = 0
    ) -> BatterySnapshot {

        BatterySnapshot(
            level: level,
            state: state,
            timestamp:
                Date(
                    timeIntervalSinceNow:
                        -hoursAgo * 3600
                )
        )
    }

    static let stubCharging =
        stub(
            level: 85,
            state: .charging
        )

    static let stubLow =
        stub(
            level: 18,
            state: .unplugged
        )

    static let stubCritical =
        stub(
            level: 7,
            state: .unplugged
        )

    static let stubFull =
        stub(
            level: 100,
            state: .full
        )
}

// MARK: - Comparable

extension BatterySnapshot: Comparable {

    static func < (
        lhs: BatterySnapshot,
        rhs: BatterySnapshot
    ) -> Bool {

        lhs.timestamp < rhs.timestamp
    }
}
