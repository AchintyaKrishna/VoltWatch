import Foundation
import SwiftData

@MainActor
final class BatteryHistoryService {

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func saveBatteryRecord(
        level: Float,
        isCharging: Bool
    ) {

        let record = BatteryRecord(
            level: level,
            isCharging: isCharging
        )

        context.insert(record)

        do {
            try context.save()
            print("Saved battery record")
        } catch {
            print("Failed to save battery record: \(error)")
        }
    }
}
