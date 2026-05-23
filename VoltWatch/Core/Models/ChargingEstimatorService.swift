import Foundation
import Combine
import OSLog

@MainActor
final class ChargingEstimatorService: ObservableObject {

    // MARK: - Published

    @Published private(set)
    var estimate: ChargingEstimate = .unavailable

    // MARK: - Dependencies

    private let monitor: any BatteryMonitoring

    // MARK: - State

    private var cancellables =
        Set<AnyCancellable>()

    private var lastLevel: Float?
    private var lastDate: Date?

    private let logger = Logger(
        subsystem: "com.voltwatch",
        category: "ChargingEstimatorService"
    )

    // MARK: - Init

    init(
        monitor: any BatteryMonitoring
    ) {

        self.monitor = monitor

        subscribe()
    }
}

// MARK: - Subscription

private extension ChargingEstimatorService {

    func subscribe() {

        monitor.batteryPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] snapshot in

                self?.process(snapshot)
            }
            .store(in: &cancellables)
    }
}

// MARK: - Processing

private extension ChargingEstimatorService {

    func process(
        _ snapshot: BatterySnapshot
    ) {

        guard snapshot.isCharging else {

            estimate = .unavailable

            resetTracking()

            return
        }

        let now = Date()

        defer {

            lastLevel = snapshot.level
            lastDate = now
        }

        guard let previousLevel = lastLevel,
              let previousDate = lastDate else {

            estimate = .unavailable

            return
        }

        let levelDifference =
            snapshot.level - previousLevel

        let timeDifference =
            now.timeIntervalSince(previousDate)

        guard levelDifference > 0,
              timeDifference > 0 else {

            return
        }

        let minutes =
            timeDifference / 60.0

        let ratePerMinute =
            Double(levelDifference)
            / minutes

        guard ratePerMinute > 0 else {

            return
        }

        let remainingPercent =
            Double(100 - snapshot.level)

        let remainingMinutes =
            Int(
                remainingPercent
                / ratePerMinute
            )

        estimate = ChargingEstimate(
            estimatedMinutesRemaining:
                remainingMinutes,
            chargeRatePerMinute:
                ratePerMinute
        )

        logger.info(
            "ETA updated: \(self.estimate.etaText)"
        )
    }

    func resetTracking() {

        lastLevel = nil
        lastDate = nil
    }
}
