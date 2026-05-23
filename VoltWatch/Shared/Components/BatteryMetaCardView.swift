// ============================================================
//  BatteryMetaCardView.swift
//  VoltWatch — Features/Battery/Components/
//
//  Card showing three stat pills (state, level quality, last updated)
//  and a short status hint below.
//
//  Reads only from BatteryViewState — no ViewModel dependency.
//  Accent color tracks the current BatteryColorLevel automatically.
// ============================================================

import SwiftUI

// MARK: - BatteryMetaCardView

struct BatteryMetaCardView: View {

    // MARK: - Input

    let viewState: BatteryViewState
    let chargingEstimate: ChargingEstimate

    // MARK: - Derived

    private var accentColor: Color { viewState.colorLevel.color }

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionLabel("BATTERY STATUS")
            pillRow
            hintRow
        }
        .padding(20)
        .voltCard(accentColor: accentColor)
        .animation(.easeInOut(duration: 0.4), value: viewState.colorLevel)
    }

    // MARK: - Sub-views

    private var pillRow: some View {
        HStack(spacing: 10) {
            // State pill: Charging / Unplugged / Full / Unknown
            StatPillView(
                systemImage: viewState.statusSymbol,
                label: viewState.statusLabel,
                accentColor: accentColor
            )

            // Level quality: Good / Medium / Low
            StatPillView(
                systemImage: levelQualityIcon,
                label: viewState.colorLevel.displayLabel,
                accentColor: accentColor
            )
            
            StatPillView(
                systemImage: "clock.arrow.circlepath",
                label: chargingEstimate.etaText,
                accentColor: .secondary

            )
        }
    }

    @ViewBuilder
    private var hintRow: some View {
        if !viewState.statusHint.isEmpty {
            HStack(spacing: 6) {
                Circle()
                    .fill(accentColor)
                    .frame(width: 6, height: 6)

                Text(viewState.statusHint)
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            .transition(.opacity)
        }
    }

    // MARK: - Helpers

    private var levelQualityIcon: String {
        switch viewState.colorLevel {
        case .high:    return "checkmark.shield.fill"
        case .medium:  return "exclamationmark.shield.fill"
        case .low:     return "xmark.shield.fill"
        case .unknown: return "questionmark.circle.fill"
        }
    }

    /// Strips "Updated " prefix and shortens unit words for tight pill layout.
    private var shortTimestamp: String {
        viewState.lastUpdatedLabel
            .replacingOccurrences(of: "Updated ", with: "")
            .replacingOccurrences(of: " minutes", with: "m")
            .replacingOccurrences(of: " minute",  with: "m")
            .replacingOccurrences(of: " seconds", with: "s")
            .replacingOccurrences(of: " second",  with: "s")
            .replacingOccurrences(of: " hours",   with: "h")
            .replacingOccurrences(of: " hour",    with: "h")
    }
}

// // MARK: - Previews

#Preview("Battery Meta Cards", traits: .sizeThatFitsLayout) {

    VStack(spacing: 14) {

        BatteryMetaCardView(
            viewState: .stubNormal,
            chargingEstimate: .unavailable
        )

        BatteryMetaCardView(
            viewState: .stubCharging,
            chargingEstimate: ChargingEstimate(
                estimatedMinutesRemaining: 40,
                chargeRatePerMinute: 0.5
            )
        )

        BatteryMetaCardView(
            viewState: .stubLow,
            chargingEstimate: .unavailable
        )

        BatteryMetaCardView(
            viewState: .stubCritical,
            chargingEstimate: .unavailable
        )
    }
    .padding(20)
    .background(Color(.systemGroupedBackground))
}

#Preview("Dark Mode", traits: .sizeThatFitsLayout) {

    BatteryMetaCardView(
        viewState: .stubCharging,
        chargingEstimate: ChargingEstimate(
            estimatedMinutesRemaining: 40,
            chargeRatePerMinute: 0.5
        )
    )
    .padding(20)
    .background(Color(.systemGroupedBackground))
    .preferredColorScheme(.dark)
}
