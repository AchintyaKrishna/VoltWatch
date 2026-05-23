import SwiftUI
import SwiftData

struct DashboardView: View {

    @StateObject private var viewModel: BatteryViewModel

    @State private var alertBannerDismissed = false

    init(viewModel: BatteryViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    // MARK: - Computed Properties

    private var showAlertBanner: Bool {
        viewModel.isAlertTriggered && !alertBannerDismissed
    }

    private var accentColor: Color {
        viewModel.viewState.colorLevel.color
    }

    // MARK: - Body

    var body: some View {

        NavigationStack {

            ZStack(alignment: .top) {

                dynamicBackground
                    .ignoresSafeArea()

                scrollContent
            }
            .navigationTitle("VoltWatch")
            .navigationBarTitleDisplayMode(.large)

            // MARK: - Toolbar

            .toolbar {

                NavigationLink {

                    HistoryView()

                } label: {

                    Image(
                        systemName:
                            "clock.arrow.circlepath"
                    )
                }
            }
        }

        // MARK: - Lifecycle

        .task {

            viewModel.onAppear()
        }

        .onDisappear {

            viewModel.onDisappear()
        }

        .onChange(
            of: viewModel.isAlertTriggered
        ) { _, isTriggered in

            if !isTriggered {

                alertBannerDismissed = false
            }
        }

        // MARK: - Animations

        .animation(
            .spring(
                duration: 0.45,
                bounce: 0.05
            ),
            value: showAlertBanner
        )

        .animation(
            .easeInOut(duration: 0.55),
            value: viewModel.viewState.colorLevel
        )
    }

    // MARK: - Background

    private var dynamicBackground: some View {

        LinearGradient(

            stops: [

                .init(
                    color:
                        accentColor.opacity(0.09),
                    location: 0.00
                ),

                .init(
                    color:
                        accentColor.opacity(0.04),
                    location: 0.22
                ),

                .init(
                    color:
                        Color(.systemGroupedBackground),
                    location: 0.42
                ),

                .init(
                    color:
                        Color(.systemGroupedBackground),
                    location: 1.00
                )
            ],

            startPoint: .top,
            endPoint: .bottom
        )
    }

    // MARK: - Scroll Content

    private var scrollContent: some View {

        ScrollView {

            LazyVStack(spacing: 20) {

                if showAlertBanner {

                    AlertBannerView(

                        viewState:
                            viewModel.viewState,

                        onDismiss: {

                            withAnimation(
                                .spring(duration: 0.35)
                            ) {

                                alertBannerDismissed = true
                            }
                        }
                    )
                    .padding(.top, 4)
                }

                heroGauge

                BatteryMetaCardView(
                    viewState: viewModel.viewState,
                    chargingEstimate: viewModel.chargingEstimate
                )

                AlertConfigCardView(
                    viewModel: viewModel
                )

                Spacer(minLength: 36)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
        }
    }

    // MARK: - Hero Gauge

    private var heroGauge: some View {

        VStack(spacing: 0) {

            CircularBatteryView(

                viewState:
                    viewModel.viewState,

                size: .large
            )
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
    }
}

// MARK: - Production Preview

extension DashboardView {

    @MainActor
    static var production: DashboardView {

        DashboardView(
            viewModel: BatteryViewModel(
                monitor: BatteryMonitorService(),
                historyService: BatteryHistoryService(
                    context:
                        PersistenceController()
                        .container
                        .mainContext
                ),
                estimatorService: ChargingEstimatorService(
                    monitor: BatteryMonitorService()
                )
            )
        )
    }
}

// MARK: - Preview

#Preview {

    Text("Dashboard Preview")
}
