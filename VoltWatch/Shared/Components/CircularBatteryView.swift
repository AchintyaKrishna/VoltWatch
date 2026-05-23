import SwiftUI

// MARK: - BatteryGaugeSize

/// Predefined size tokens for CircularBatteryView.
/// All visual measurements derive from `diameter` — no per-size overrides.
enum BatteryGaugeSize {

    case small          // 88pt  — list rows, compact cells
    case medium         // 180pt — card default
    case large          // 260pt — dashboard hero
    case custom(CGFloat)

    // MARK: Core

    var diameter: CGFloat {
        switch self {
        case .small:         return 88
        case .medium:        return 180
        case .large:         return 260
        case .custom(let d): return d
        }
    }

    // MARK: Derived — all scale from diameter

    var lineWidth:      CGFloat { diameter * 0.072  }
    var fontSize:       CGFloat { diameter * 0.230  }
    var symbolSize:     CGFloat { diameter * 0.100  }
    var labelSize:      CGFloat { diameter * 0.082  }
    var hintSize:       CGFloat { diameter * 0.068  }
    var tipDotSize:     CGFloat { lineWidth  * 1.15 }
    var glowRadius:     CGFloat { lineWidth  * 1.20 }

    // MARK: Visibility thresholds

    var showsLabel: Bool {
        switch self {
        case .small:         return false
        case .custom(let d): return d >= 130
        default:             return true
        }
    }

    var showsHint: Bool {
        switch self {
        case .large:         return true
        case .custom(let d): return d >= 220
        default:             return false
        }
    }
}

// MARK: - CircularBatteryView

struct CircularBatteryView: View {

    // MARK: Input
    let viewState: BatteryViewState
    var size: BatteryGaugeSize = .medium

    // MARK: Animation State
    @State private var progress:    Double  = 0
    @State private var glowPulse:   Bool    = false  // charging: glow intensity
    @State private var ringPulse:   Bool    = false  // critical: ring opacity
    @State private var boltScale:   CGFloat = 1.0    // charging: bolt icon scale

    // MARK: Derived
    private var accentColor: Color  { viewState.colorLevel.color }
    private var arcRadius:   CGFloat { (size.diameter - size.lineWidth) / 2 }
    private var tipAngle:    Angle   { .degrees(-90 + 360 * progress) }

    private var progressGradient: LinearGradient {
        LinearGradient(
            colors: [accentColor.opacity(0.62), accentColor],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    // MARK: Body
    var body: some View {
        ZStack {
            ambientGlow
            trackRing
            progressRing
            tipDot
            centerContent
        }
        .frame(width: size.diameter, height: size.diameter)
        .onAppear(perform: startAnimations)
        .onChange(of: viewState.normalizedLevel) { _, newLevel in
            animateProgress(to: newLevel)
        }
        .onChange(of: viewState.isCharging) { _, _ in
            syncChargingAnimation()
        }
        .onChange(of: viewState.isCritical) { _, _ in
            syncCriticalAnimation()
        }
    }
}

// MARK: - View Layers

private extension CircularBatteryView {

    // MARK: Layer 1 — Ambient glow

    var ambientGlow: some View {
        Circle()
            .fill(accentColor.opacity(0.06))
            .scaleEffect(1.18)
            .blur(radius: size.diameter * 0.10)
            .animation(.easeInOut(duration: 0.55), value: viewState.colorLevel)
    }

    // MARK: Layer 2 — Track ring

    var trackRing: some View {
        Circle()
            .stroke(
                accentColor.opacity(0.12),
                style: StrokeStyle(lineWidth: size.lineWidth, lineCap: .round)
            )
            .animation(.easeInOut(duration: 0.50), value: viewState.colorLevel)
    }

    // MARK: Layer 3 — Progress ring

    var progressRing: some View {
        Circle()
            .trim(from: 0, to: progress)
            .stroke(
                progressGradient,
                style: StrokeStyle(lineWidth: size.lineWidth, lineCap: .round)
            )
            .rotationEffect(.degrees(-90))
            // Glow: stronger while charging
            .shadow(
                color: accentColor.opacity(glowPulse ? 0.58 : 0.26),
                radius: glowPulse ? size.glowRadius * 2.2 : size.glowRadius
            )
            // Critical: ring pulses between full and dim
            .opacity(viewState.isCritical ? (ringPulse ? 1.0 : 0.44) : 1.0)
            .animation(.easeInOut(duration: 0.50), value: viewState.colorLevel)
    }

    // MARK: Layer 4 — Tip dot

    @ViewBuilder
    var tipDot: some View {
        if progress > 0.012 {
            Circle()
                .fill(accentColor)
                .frame(width: size.tipDotSize, height: size.tipDotSize)
                .offset(y: -arcRadius)
                .rotationEffect(tipAngle)
                .shadow(color: accentColor.opacity(0.88), radius: size.tipDotSize * 0.7)
                .animation(.spring(duration: 0.7, bounce: 0.15), value: progress)
        }
    }

    // MARK: Layer 5 — Center content

    var centerContent: some View {
        VStack(spacing: size.diameter * 0.017) {
            percentageLabel
            if size.showsLabel { stateLabel  }
            if size.showsHint  { hintLabel   }
        }
        .padding(.horizontal, size.lineWidth * 2.6)
    }

    // MARK: Center sub-views

    var percentageLabel: some View {
        HStack(alignment: .top, spacing: size.diameter * 0.010) {
            Text(numericText)
                .font(.system(size: size.fontSize, weight: .bold, design: .rounded))
                .foregroundStyle(viewState.isUnknown ? Color.secondary : accentColor)
                .contentTransition(.numericText())
                .animation(.spring(duration: 0.45), value: numericText)
                .minimumScaleFactor(0.50)
                .lineLimit(1)

            if !viewState.isUnknown {
                Text("%")
                    .font(.system(size: size.symbolSize, weight: .semibold, design: .rounded))
                    .foregroundStyle(accentColor.opacity(0.70))
                    .offset(y: size.fontSize * 0.09)
            }
        }
    }

    @ViewBuilder
    var stateLabel: some View {
        HStack(spacing: 4) {
            if viewState.isCharging {
                Image(systemName: "bolt.fill")
                    .font(.system(size: size.labelSize * 0.92, weight: .bold))
                    .foregroundStyle(accentColor)
                    .scaleEffect(boltScale)
            }
            Text(viewState.statusLabel)
                .font(.system(size: size.labelSize, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
        }
        .animation(.spring(duration: 0.40), value: viewState.isCharging)
    }

    @ViewBuilder
    var hintLabel: some View {
        if !viewState.statusHint.isEmpty {
            Text(viewState.statusHint)
                .font(.system(size: size.hintSize, weight: .regular, design: .rounded))
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
    }

    var numericText: String {
        viewState.isUnknown
            ? "–"
            : viewState.percentageText.replacingOccurrences(of: "%", with: "")
    }
}

// MARK: - Animation Control

private extension CircularBatteryView {

    func startAnimations() {
        // Spring fill from zero for a satisfying entry
        withAnimation(.spring(duration: 1.0, bounce: 0.22).delay(0.12)) {
            progress = viewState.normalizedLevel
        }
        syncChargingAnimation()
        syncCriticalAnimation()
    }

    func animateProgress(to value: Double) {
        withAnimation(.spring(duration: 0.70, bounce: 0.12)) {
            progress = value
        }
    }

    func syncChargingAnimation() {
        if viewState.isCharging {
            withAnimation(.easeInOut(duration: 1.35).repeatForever(autoreverses: true)) {
                glowPulse = true
                boltScale = 1.30
            }
        } else {
            withAnimation(.easeOut(duration: 0.35)) {
                glowPulse = false
                boltScale = 1.0
            }
        }
    }

    func syncCriticalAnimation() {
        if viewState.isCritical {
            withAnimation(.easeInOut(duration: 0.60).repeatForever(autoreverses: true)) {
                ringPulse = true
            }
        } else {
            withAnimation(.easeOut(duration: 0.28)) {
                ringPulse = false
            }
        }
    }
}

// MARK: - Previews

#Preview("Size Scale", traits: .sizeThatFitsLayout) {
    VStack(spacing: 32) {
        CircularBatteryView(viewState: .stubCharging, size: .large)

        HStack(spacing: 20) {
            CircularBatteryView(viewState: .stubNormal)
            CircularBatteryView(viewState: .stubLow)
        }

        HStack(spacing: 16) {
            CircularBatteryView(viewState: .stubFull,     size: .small)
            CircularBatteryView(viewState: .stubNormal,   size: .small)
            CircularBatteryView(viewState: .stubLow,      size: .small)
            CircularBatteryView(viewState: .stubCritical, size: .small)
        }
    }
    .padding(32)
    .background(Color(.systemBackground))
}

#Preview("Dark – Critical", traits: .sizeThatFitsLayout) {
    CircularBatteryView(viewState: .stubCritical, size: .large)
        .padding(48)
        .background(Color(.systemBackground))
        .preferredColorScheme(.dark)
}
