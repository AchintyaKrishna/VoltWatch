import SwiftUI
import SwiftData

struct HistoryView: View {

    @Query(
        sort: \BatteryRecord.timestamp,
        order: .reverse
    )
    private var records: [BatteryRecord]

    var body: some View {

        NavigationStack {

            Group {

                if records.isEmpty {

                    emptyState

                } else {

                    historyList
                }
            }
            .navigationTitle("Battery History")
        }
    }
}

// MARK: - History List

private extension HistoryView {

    var historyList: some View {

        List(records) { record in

            HStack(spacing: 16) {

                batteryIcon(for: record)

                VStack(alignment: .leading, spacing: 4) {

                    Text("\(record.level)%")
                        .font(.headline)

                    Text(
                        record.timestamp.formatted(
                            date: .abbreviated,
                            time: .shortened
                        )
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

                Spacer()

                statusBadge(for: record)
            }
            .padding(.vertical, 6)
        }
    }
}

// MARK: - Empty State

private extension HistoryView {

    var emptyState: some View {

        VStack(spacing: 16) {

            Image(systemName: "battery.0")
                .font(.system(size: 56))

            Text("No Battery History Yet")
                .font(.title3)
                .fontWeight(.semibold)

            Text(
                "Battery records will appear automatically while monitoring is active."
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .padding(.horizontal)
        }
    }
}

// MARK: - Components

private extension HistoryView {

    @ViewBuilder
    func batteryIcon(
        for record: BatteryRecord
    ) -> some View {

        Image(
            systemName:
                record.isCharging
                ? "battery.100.bolt"
                : "battery.75"
        )
        .font(.title2)
        .foregroundStyle(
            record.isCharging
            ? .green
            : .blue
        )
    }

    @ViewBuilder
    func statusBadge(
        for record: BatteryRecord
    ) -> some View {

        Text(
            record.isCharging
            ? "Charging"
            : "Unplugged"
        )
        .font(.caption)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            record.isCharging
            ? Color.green.opacity(0.2)
            : Color.gray.opacity(0.2)
        )
        .clipShape(Capsule())
    }
}

#Preview {

    HistoryView()
}
