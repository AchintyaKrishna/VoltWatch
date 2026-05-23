import Foundation
import Combine
import UIKit
import OSLog

@MainActor
final class BatteryMonitorService: BatteryMonitoring {

    // MARK: - Publisher

    private let subject =
        CurrentValueSubject<
            BatterySnapshot,
            Never
        >(
            BatterySnapshot(
                level: 0.0,
                state: .unknown,
                timestamp: Date()
            )
        )

    var batteryPublisher:
        AnyPublisher<BatterySnapshot, Never> {

        subject.eraseToAnyPublisher()
    }

    // MARK: - Protocol Requirement

    var currentSnapshot: BatterySnapshot {

        current
    }

    // MARK: - State

    private var cancellables =
        Set<AnyCancellable>()

    private let logger = Logger(
        subsystem: "com.voltwatch",
        category: "BatteryMonitorService"
    )

    private var current =
        BatterySnapshot(
            level: 0.0,
            state: .unknown,
            timestamp: Date()
        )

    // MARK: - Init

    init() {

        UIDevice.current
            .isBatteryMonitoringEnabled = true

        subscribeToNotifications()

        publishCurrentSnapshot()

        logger.info(
            "BatteryMonitorService initialized."
        )
    }

    // MARK: - Lifecycle

    func startMonitoring() {

        UIDevice.current
            .isBatteryMonitoringEnabled = true

        publishCurrentSnapshot()

        logger.info(
            "Battery monitoring started."
        )
    }

    func stopMonitoring() {

        logger.info(
            "Battery monitoring stopped."
        )
    }
}

// MARK: - Notifications

private extension BatteryMonitorService {

    func subscribeToNotifications() {

        NotificationCenter.default
            .publisher(
                for:
                    UIDevice
                    .batteryLevelDidChangeNotification
            )
            .sink { [weak self] _ in

                self?.publishCurrentSnapshot()
            }
            .store(in: &cancellables)

        NotificationCenter.default
            .publisher(
                for:
                    UIDevice
                    .batteryStateDidChangeNotification
            )
            .sink { [weak self] _ in

                self?.publishCurrentSnapshot()

                self?.handleChargingFeedback()
            }
            .store(in: &cancellables)
    }
}

// MARK: - Battery Snapshot

private extension BatteryMonitorService {

    func publishCurrentSnapshot() {

        let rawLevel =
            UIDevice.current.batteryLevel

        let percentage: Float

        if rawLevel < 0 {

            percentage = 0.0

        } else {

            let systemPercentage =
                Int(rawLevel * 100)

            percentage =
                Float(systemPercentage)
        }

        let snapshot =
            BatterySnapshot(
                level: percentage,
                state: mapBatteryState(
                    UIDevice.current.batteryState
                ),
                timestamp: Date()
            )

        current = snapshot

        subject.send(snapshot)

        logger.info(
            "Battery updated: \(Int(snapshot.level))%"
        )
    }

    func mapBatteryState(
        _ state: UIDevice.BatteryState
    ) -> BatteryState {

        switch state {

        case .charging:
            return .charging

        case .full:
            return .full

        case .unplugged:
            return .unplugged

        case .unknown:
            return .unknown

        @unknown default:
            return .unknown
        }
    }
}

// MARK: - Bonus: Plug-in Feedback

private extension BatteryMonitorService {

    func handleChargingFeedback() {

        if UIDevice.current.batteryState
            == .charging {

            let generator =
                UINotificationFeedbackGenerator()

            generator.prepare()

            generator.notificationOccurred(
                .success
            )

            logger.info(
                "Charging connected — haptic triggered."
            )
        }
    }
}
