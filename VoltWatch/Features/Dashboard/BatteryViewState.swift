import Foundation

// MARK: - BatteryViewState

/// A complete, render-ready description of the battery screen.
///
/// Every string is already localisation-ready (using `RelativeDateTimeFormatter`).
/// Every numeric value is already clamped and safe to bind to SwiftUI controls.
///
/// **Equatable** so the ViewModel can use `removeDuplicates()` to suppress
/// redundant SwiftUI re-renders.
struct BatteryViewState: Equatable {

    // MARK: Stored Properties

    /// Formatted battery percentage. "72%" or "–" when unknown.
    let percentageText: String

    /// Human-readable status. "Charging", "Unplugged", "Full", "Unknown".
    let statusLabel: String

    /// SF Symbol name matching the current state (e.g. `"battery.100percent.bolt"`).
    let statusSymbol: String

    /// Semantic color classification for the battery indicator.
    let colorLevel: BatteryColorLevel

    /// Normalised level for `ProgressView` / gauge. Always 0.0–1.0.
    let normalizedLevel: Double

    let isCharging: Bool
    let isLow: Bool
    let isCritical: Bool
    let isUnknown: Bool

    /// A short motivational/warning label below the gauge.
    /// Examples: "Battery is looking good", "Consider charging soon", "Charge now!"
    let statusHint: String

    /// Relative timestamp. "Updated just now", "Updated 3 minutes ago", etc.
    let lastUpdatedLabel: String
}

// MARK: - Mapping from BatterySnapshot

extension BatteryViewState {

    /// Primary mapping from domain model → UI state.
    /// All formatting happens here — the ViewModel just calls this init.
    init(snapshot: BatterySnapshot) {
        self.percentageText  = snapshot.percentageString
        self.statusLabel     = snapshot.state.displayName
        self.statusSymbol    = snapshot.state.systemImageName
        self.colorLevel      = BatteryColorLevel(percentage: snapshot.percentage)
        self.normalizedLevel = snapshot.normalizedLevel
        self.isCharging      = snapshot.isCharging
        self.isLow           = snapshot.isLow
        self.isCritical      = snapshot.isCritical
        self.isUnknown       = snapshot.isUnknown
        self.statusHint      = Self.hint(for: snapshot)
        self.lastUpdatedLabel = Self.formatTimestamp(snapshot.timestamp)
    }

    // MARK: - Placeholder (shown before first real reading)

    /// Returned by the ViewModel before `startMonitoring()` fires its first event.
    static let placeholder = BatteryViewState(
        percentageText:   "–",
        statusLabel:      "Reading…",
        statusSymbol:     "battery.0percent",
        colorLevel:       .unknown,
        normalizedLevel:  0,
        isCharging:       false,
        isLow:            false,
        isCritical:       false,
        isUnknown:        true,
        statusHint:       "",
        lastUpdatedLabel: ""
    )
}

// MARK: - Private Formatting

private extension BatteryViewState {

    static func hint(for snapshot: BatterySnapshot) -> String {
        if snapshot.isUnknown         { return "Battery status unavailable" }
        if snapshot.state == .full    { return "Fully charged" }
        if snapshot.isCharging        { return "Charging…" }
        if snapshot.isCritical        { return "Charge now!" }
        if snapshot.isLow             { return "Consider charging soon" }
        return "Battery is looking good"
    }

    static func formatTimestamp(_ date: Date) -> String {
        guard date.timeIntervalSinceNow < 0 else { return "Updated just now" }
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        formatter.formattingContext = .standalone
        return "Updated \(formatter.localizedString(for: date, relativeTo: .now))"
    }
}

// MARK: - Preview Stubs

extension BatteryViewState {
    static let stubNormal   = BatteryViewState(snapshot: .stub())
    static let stubCharging = BatteryViewState(snapshot: .stubCharging)
    static let stubLow      = BatteryViewState(snapshot: .stubLow)
    static let stubCritical = BatteryViewState(snapshot: .stubCritical)
    static let stubFull     = BatteryViewState(snapshot: .stubFull)
}
