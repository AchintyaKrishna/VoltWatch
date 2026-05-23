import UIKit

@MainActor
final class AppDelegate: NSObject, UIApplicationDelegate {

    struct AppServices {

        let persistence = PersistenceController()

        let monitor = BatteryMonitorService()
    }

    var services: AppServices?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions:
        [UIApplication.LaunchOptionsKey : Any]? = nil
    ) -> Bool {

        services = AppServices()
        
        BackgroundTaskService.shared.register()

        BackgroundTaskService.shared
            .scheduleAppRefresh()

        return true
    }
}
