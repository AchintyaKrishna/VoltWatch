// ============================================================
//  BatteryColorLevel+SwiftUI.swift
//  VoltWatch — Shared/Theme/
//
//  Maps BatteryColorLevel → SwiftUI Color.
//  Uses adaptive system colors — no Assets.xcassets required.
//  Isolated here so Core/Models/ has zero SwiftUI dependency.
// ============================================================

import SwiftUI

extension BatteryColorLevel {

    // MARK: - Primary Color

    /// Adaptive indicator color. Switches with dark/light mode automatically.
    var color: Color {
        switch self {
        case .high:    return Color(.systemGreen)
        case .medium:  return Color(.systemOrange)   // orange > yellow for legibility
        case .low:     return Color(.systemRed)
        case .unknown: return Color(.secondaryLabel)
        }
    }

    // MARK: - Derived Tones

    /// Subtle fill for icon containers and card backgrounds.
    var tintColor: Color { color.opacity(0.14) }

    /// Bold fill for active elements (buttons, fills).
    var strongColor: Color { color.opacity(0.85) }

    /// For use on colored backgrounds — always white or near-white.
    var contrastColor: Color { .white }
}
