import SwiftData

@MainActor
final class PersistenceController {

    let container: ModelContainer

    init() {

        do {

            container = try ModelContainer(
                for: BatteryRecord.self
            )

        } catch {

            fatalError(
                "Failed to create ModelContainer: \(error)"
            )
        }
    }
}
