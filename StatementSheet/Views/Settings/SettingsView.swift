import SwiftUI

struct SettingsView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = true

    var body: some View {
        List {
            Section("About") {
                LabeledContent("Version", value: "1.0.0")
                LabeledContent("Build", value: "1")
            }

            Section("Data") {
                Button("Replay Onboarding") {
                    hasCompletedOnboarding = false
                }
            }

            Section("Export") {
                HStack {
                    Image(systemName: "tablecells")
                        .foregroundStyle(.blue)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("CSV")
                            .font(.subheadline)
                        Text("Available")
                            .font(.caption)
                            .foregroundStyle(.green)
                    }
                }

                HStack {
                    Image(systemName: "doc.richtext")
                        .foregroundStyle(.secondary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Excel (XLSX)")
                            .font(.subheadline)
                        Text("Coming soon")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }

                HStack {
                    Image(systemName: "link")
                        .foregroundStyle(.secondary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Google Sheets")
                            .font(.subheadline)
                        Text("Coming soon")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
            }

            Section {
                Text("StatementSheet processes all data on your device. No data is sent to external servers.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } header: {
                Text("Privacy")
            }
        }
        .navigationTitle("Settings")
    }
}
