import Foundation
import Combine
import OSLog

// MARK: - BatteryViewModel

@MainActor
final class BatteryViewModel: ObservableObject {

    // MARK: - Output: UI State

    @Published private(set)
    var viewState: BatteryViewState = .placeholder

    @Published private(set)
    var isAlertTriggered: Bool = false
    

    @Published private(set)
    var alertValidationError: String? = nil

    @Published private(set)
    var confirmedThreshold: Int = 20

    // MARK: - Input State

    @Published
    var alertThresholdText: String = "20"

    @Published
    var isAlertEnabled: Bool = false
    
    @Published private(set)
    var chargingEstimate: ChargingEstimate =
        .unavailable

    // MARK: - Constants

    nonisolated static let defaultThreshold: Int = 20

    // MARK: - Dependencies

    private let monitor: any BatteryMonitoring

    private let historyService: BatteryHistoryService
    private let estimatorService: ChargingEstimatorService

    // MARK: - Reactive State

    nonisolated(unsafe)
    private let validatedThresholdSubject =
        CurrentValueSubject<Int, Never>(20)

    private var cancellables =
        Set<AnyCancellable>()

    private let logger = Logger(
        subsystem: "com.voltwatch",
        category: "BatteryViewModel"
    )

    // MARK: - Init

    init(
        monitor: any BatteryMonitoring,
        historyService: BatteryHistoryService,
        estimatorService: ChargingEstimatorService
    ) {

        self.monitor = monitor
        self.historyService = historyService
        self.estimatorService = estimatorService

        setupPipelines()
    }

    // MARK: - Lifecycle

    func onAppear() {

        Task {

            await NotificationService
                .shared
                .requestPermission()
        }

        monitor.startMonitoring()

        logger.info(
            "BatteryViewModel appeared — monitoring started."
        )
    }

    func onDisappear() {

        monitor.stopMonitoring()

        logger.info(
            "BatteryViewModel disappeared — monitoring stopped."
        )
    }

    // MARK: - User Actions

    func setThreshold(_ value: Int) {

        let clamped = value.clamped(
            to: AlertThresholdValidator.validRange
        )

        alertThresholdText = "\(clamped)"
    }

    func resetAlertConfig() {

        isAlertEnabled = false

        setThreshold(Self.defaultThreshold)

        isAlertTriggered = false
    }
}

// MARK: - Combine Pipelines

private extension BatteryViewModel {

    func setupPipelines() {

        bindBatteryState()

        bindAlertThresholdValidation()

        bindAlertTrigger()
        
        bindChargingEstimate()
    }
    
    func bindChargingEstimate() {

        estimatorService.$estimate
            .receive(on: DispatchQueue.main)
            .assign(to: &$chargingEstimate)
    }

    // MARK: Battery → ViewState

    func bindBatteryState() {

        monitor.batteryPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] snapshot in

                guard let self else {
                    return
                }

                self.viewState = BatteryViewState(
                    snapshot: snapshot
                )

                self.historyService
                    .saveBatteryRecord(
                        level: snapshot.level,
                        isCharging: snapshot.isCharging
                    )
            }
            .store(in: &cancellables)
    }

    // MARK: Threshold Validation

    func bindAlertThresholdValidation() {

        $alertThresholdText
            .map(
                AlertThresholdValidator.sanitise
            )
            .debounce(
                for: .milliseconds(400),
                scheduler: DispatchQueue.main
            )
            .removeDuplicates()
            .map(
                AlertThresholdValidator.validate
            )
            .sink { [weak self] result in

                guard let self else {
                    return
                }

                switch result {

                case .valid(let threshold):

                    self.alertValidationError = nil

                    self.confirmedThreshold =
                        threshold

                    self
                        .validatedThresholdSubject
                        .send(threshold)

                    self.logger.debug(
                        "Threshold validated: \(threshold)%"
                    )

                case .invalid(let message):

                    self.alertValidationError =
                        message

                    self.logger.debug(
                        "Threshold validation failed: \(message)"
                    )
                }
            }
            .store(in: &cancellables)
    }

    // MARK: Alert Trigger Detection

    func bindAlertTrigger() {

        Publishers.CombineLatest3(
            monitor.batteryPublisher,
            validatedThresholdSubject,
            $isAlertEnabled
        )
        .map {
            snapshot,
            threshold,
            isEnabled in

            guard isEnabled else {
                return false
            }

            return snapshot.breaches(
                threshold: threshold
            )
        }
        .removeDuplicates()
        .receive(on: DispatchQueue.main)
        .sink { [weak self] triggered in

            guard let self else {
                return
            }

            self.isAlertTriggered =
                triggered

            if triggered {

                NotificationService
                    .shared
                    .sendBatteryAlert(
                        percentage:
                            self
                            .confirmedThreshold
                    )
            }
        }
        .store(in: &cancellables)
    }
}

// MARK: - Helpers

private extension Int {

    func clamped(
        to range: ClosedRange<Int>
    ) -> Int {

        Swift.min(
            Swift.max(
                self,
                range.lowerBound
            ),
            range.upperBound
        )
    }
}
