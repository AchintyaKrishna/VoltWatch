import Foundation
import UserNotifications

@MainActor
final class NotificationService {

    static let shared = NotificationService()

    private init() {}

    // MARK: - Request Permission

    func requestPermission() async {

        do {

            let granted =
            try await UNUserNotificationCenter
                .current()
                .requestAuthorization(
                    options: [
                        .alert,
                        .sound,
                        .badge
                    ]
                )

            print("Notification permission: \(granted)")

        } catch {

            print(
                "Notification permission error: \(error)"
            )
        }
    }

    // MARK: - Trigger Notification

    func sendBatteryAlert(
        percentage: Int
    ) {

        let content = UNMutableNotificationContent()

        content.title = "VoltWatch Alert"

        content.body =
            "Battery reached \(percentage)%"

        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current()
            .add(request)
    }
}
