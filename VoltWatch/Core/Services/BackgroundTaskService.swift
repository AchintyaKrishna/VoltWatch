import Foundation
import BackgroundTasks

final class BackgroundTaskService {

    // MARK: - Singleton

    static let shared =
        BackgroundTaskService()

    private init() {}

    // MARK: - Constants

    private let taskIdentifier =
        "com.achintya.voltwatch.refresh"

    // MARK: - Register

    func register() {

        BGTaskScheduler.shared.register(
            forTaskWithIdentifier:
                taskIdentifier,
            using: nil
        ) { task in

            self.handleAppRefresh(
                task: task as! BGAppRefreshTask
            )
        }
    }

    // MARK: - Schedule

    func scheduleAppRefresh() {

        let request =
            BGAppRefreshTaskRequest(
                identifier: taskIdentifier
            )

        request.earliestBeginDate =
            Date(
                timeIntervalSinceNow:
                    15 * 60
            )

        do {

            try BGTaskScheduler.shared
                .submit(request)

            print(
                "Background refresh scheduled."
            )

        } catch {

            print(
                "Failed to schedule task: \(error)"
            )
        }
    }

    // MARK: - Handle Task

    private func handleAppRefresh(
        task: BGAppRefreshTask
    ) {

        // Schedule next refresh
        scheduleAppRefresh()

        task.expirationHandler = {

            task.setTaskCompleted(
                success: false
            )
        }

        // Lightweight completion
        task.setTaskCompleted(
            success: true
        )
    }
}
