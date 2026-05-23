import SwiftUI

struct AlertConfigCardView: View {

    @ObservedObject var viewModel: BatteryViewModel

    @FocusState private var isInputFocused: Bool

    @State private var saveState: SaveButtonState = .idle

    enum SaveButtonState: Equatable {
        case idle
        case saved
    }

    private var accentColor: Color {

        viewModel.isAlertEnabled
        ? viewModel.viewState.colorLevel.color
        : Color(.secondaryLabel)
    }

    private var isSaveEnabled: Bool {

        viewModel.alertValidationError == nil &&
        saveState == .idle
    }

    var body: some View {

        VStack(alignment: .leading, spacing: 0) {

            Text("ALERT SETTINGS")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.bottom, 16)

            toggleRow

            if viewModel.isAlertEnabled {
                expandedSection
            }
        }
        .padding(20)
        .voltCard(accentColor: accentColor)
    }

    private var toggleRow: some View {

        HStack(spacing: 14) {

            Image(systemName: "bell.badge.fill")

            VStack(alignment: .leading, spacing: 3) {

                Text("Battery Alerts")
                    .font(.headline)

                Text(
                    viewModel.isAlertEnabled
                    ? "Alert at \(viewModel.confirmedThreshold)%"
                    : "Tap to enable"
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer()

            Toggle(
                "Battery Alerts",
                isOn: $viewModel.isAlertEnabled
            )
            .labelsHidden()
        }
    }

    private var expandedSection: some View {

        VStack(alignment: .leading, spacing: 16) {

            Divider()

            thresholdRow

            validationErrorRow

            saveButton
        }
        .padding(.top, 16)
    }

    private var thresholdRow: some View {

        HStack {

            VStack(alignment: .leading) {

                Text("Alert threshold")
                    .font(.headline)

                Text("Notify when battery drops below")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            thresholdInputField
        }
    }

    private var thresholdInputField: some View {

        HStack {

            TextField(
                "20",
                text: $viewModel.alertThresholdText
            )
            .keyboardType(.numberPad)
            .multilineTextAlignment(.center)
            .frame(width: 60)
            .focused($isInputFocused)

            Text("%")
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    @ViewBuilder
    private var validationErrorRow: some View {

        if let error = viewModel.alertValidationError {

            Text(error)
                .foregroundStyle(.red)
                .font(.caption)
        }
    }

    private var saveButton: some View {

        Button(action: handleSave) {

            Text(
                saveState == .saved
                ? "Saved!"
                : "Save Alert"
            )
            .frame(maxWidth: .infinity)
            .frame(height: 50)
        }
        .buttonStyle(.borderedProminent)
        .disabled(!isSaveEnabled)
    }

    private func handleSave() {

        guard viewModel.alertValidationError == nil else {
            return
        }

        isInputFocused = false

        saveState = .saved

        Task { @MainActor in

            try? await Task.sleep(for: .seconds(2))

            saveState = .idle
        }
    }
}

#Preview {
    Text("Alert Config Preview")
}
