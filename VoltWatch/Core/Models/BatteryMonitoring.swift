import Combine
protocol BatteryMonitoring: AnyObject {

    var currentSnapshot: BatterySnapshot { get }
    var batteryPublisher: AnyPublisher<BatterySnapshot, Never> { get }
    func startMonitoring()

    func stopMonitoring()

    var levelPublisher: AnyPublisher<Float, Never> { get }

    var statePublisher: AnyPublisher<BatteryState, Never> { get }

    var isChargingPublisher: AnyPublisher<Bool, Never> { get }

    func thresholdPublisher(for threshold: Int) -> AnyPublisher<BatterySnapshot, Never>
}

extension BatteryMonitoring {

    var levelPublisher: AnyPublisher<Float, Never> {
        batteryPublisher
            .map(\.level)
            .removeDuplicates()
            .eraseToAnyPublisher()
    }

    var statePublisher: AnyPublisher<BatteryState, Never> {
        batteryPublisher
            .map(\.state)
            .removeDuplicates()
            .eraseToAnyPublisher()
    }

    var isChargingPublisher: AnyPublisher<Bool, Never> {
        batteryPublisher
            .map(\.isCharging)
            .removeDuplicates()
            .eraseToAnyPublisher()
    }

    func thresholdPublisher(for threshold: Int) -> AnyPublisher<BatterySnapshot, Never> {
        batteryPublisher
            .filter { $0.breaches(threshold: threshold) }
            .eraseToAnyPublisher()
    }
}
