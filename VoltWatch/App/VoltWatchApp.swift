import SwiftUI
import SwiftData

@main
struct VoltWatchApp: App {

    // MARK: - App Delegate

    @UIApplicationDelegateAdaptor(AppDelegate.self)
    private var appDelegate

    // MARK: - Body

    var body: some Scene {

        WindowGroup {

            rootView
                .modelContainer(
                    appDelegate
                        .services!
                        .persistence
                        .container
                )
        }
    }

    // MARK: - Root View

    @MainActor
    @ViewBuilder
    private var rootView: some View {

        if let services = appDelegate.services {

            DashboardView(

                viewModel: BatteryViewModel(
                    monitor: services.monitor,
                    historyService: BatteryHistoryService(
                        context:
                            services
                            .persistence
                            .container
                            .mainContext
                    ),
                    estimatorService: ChargingEstimatorService(
                        monitor: services.monitor
                    )
                )
            )

        } else {

            ProgressView("Starting…")
        }
    }
}
