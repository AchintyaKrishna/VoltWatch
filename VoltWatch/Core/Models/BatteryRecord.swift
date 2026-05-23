import Foundation
import SwiftData

@Model
final class BatteryRecord {

    var level: Float
    var isCharging: Bool
    var timestamp: Date

    init(
        level: Float,
        isCharging: Bool,
        timestamp: Date = .now
    ) {
        self.level = level
        self.isCharging = isCharging
        self.timestamp = timestamp
    }
}
