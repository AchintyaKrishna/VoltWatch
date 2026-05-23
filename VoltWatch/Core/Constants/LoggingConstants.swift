// ============================================================
//  LoggingConstants.swift
//  VoltWatch — Core/Services/
//
//  Single source of truth for all battery logging configuration.
//
//  ⚠️  iOS Background Execution Reality Check
//  ─────────────────────────────────────────────────────────
//  iOS does NOT allow apps to run arbitrary code in the
//  background on a fixed schedule. The constants below reflect
//  what we REQUEST from the system — actual delivery timing
//  is controlled entirely by iOS based on:
//    • Device battery level
//    • Thermal state
//    • Historical app usage patterns
//    • Low Power Mode status
//    • Whether the device is charging
//
//  What you can actually guarantee:
//    ✅ FOREGROUND  — Timer fires every 15 min reliably
//    ⚠️  BACKGROUND  — BGAppRefreshTask fires at iOS's discretion
//                      (could be 15 min, could be hours, never guaranteed)
// ============================================================

import Foundation

// MARK: - LoggingConstants

enum LoggingConstants {

    // MARK: - Foreground Logging

    /// Exact interval between foreground log events.
    /// Timer fires precisely every 15 minutes while the app is active.
    static let foregroundLogInterval: TimeInterval = 15 * 60   // 900 s

    /// Minimum time that must elapse before a duplicate save is allowed.
    /// Prevents flooding the store on rapid app state transitions.
    static let minimumSaveDebouncInterval: TimeInterval = 60    // 1 min

    // MARK: - Background Task

    /// BGTaskScheduler identifier.
    ///
    /// ⚠️  MUST match the value in Info.plist under
    ///     "BGTaskSchedulerPermittedIdentifiers". If not declared there,
    ///     BGTaskScheduler.submit() will throw and the task will never run.
    ///
    ///     Add to Info.plist:
    ///     <key>BGTaskSchedulerPermittedIdentifiers</key>
    ///     <array>
    ///         <string>com.voltwatch.battery.refresh</string>
    ///     </array>
    static let backgroundRefreshIdentifier = "com.voltwatch.battery.refresh"

    /// The MINIMUM time iOS should wait before delivering the refresh task.
    /// iOS may wait much longer — this is a floor, not a ceiling.
    static let backgroundRefreshEarliestInterval: TimeInterval = 15 * 60  // 900 s

    // MARK: - Data Retention

    /// Records older than this are pruned by the background refresh handler.
    static let defaultRetentionDays = 30

    // MARK: - Fetch Limits

    /// Default maximum records returned for dashboard/analytics queries.
    static let defaultFetchLimit = 500
}
