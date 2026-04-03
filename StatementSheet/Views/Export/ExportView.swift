import SwiftUI
import SwiftData

struct ExportView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = ExportViewModel()
    let statement: ImportedStatement

    var body: some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 8) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 36))
                    .foregroundStyle(.blue)

                Text("Export Transactions")
                    .font(.title3.bold())

                Text("\(statement.transactionCount) transactions from \(statement.fileName)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 24)

            // Format selection
            VStack(alignment: .leading, spacing: 12) {
                Text("Export Format")
                    .font(.headline)
                    .padding(.horizontal)

                ForEach(viewModel.availableFormats) { format in
                    ExportFormatRow(
                        format: format,
                        isSelected: viewModel.selectedFormat == format
                    ) {
                        if format.isAvailable {
                            viewModel.selectedFormat = format
                        }
                    }
                }
            }

            Spacer()

            // Error
            if let error = viewModel.errorMessage {
                ErrorBanner(message: error)
                    .padding(.horizontal)
            }

            // Export button
            Button {
                viewModel.export()
            } label: {
                Label("Export \(viewModel.selectedFormat.rawValue)", systemImage: "arrow.down.doc")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(.blue)
            .disabled(viewModel.isExporting)
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .navigationTitle("Export")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Close") { dismiss() }
            }
        }
        .sheet(isPresented: $viewModel.showShareSheet) {
            if let url = viewModel.exportedFileURL {
                ShareSheet(activityItems: [url])
            }
        }
        .onAppear {
            viewModel.statement = statement
            viewModel.setup(modelContext: modelContext)
        }
    }
}

struct ExportFormatRow: View {
    let format: ExportFormat
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: format.icon)
                    .font(.title3)
                    .foregroundStyle(format.isAvailable ? .blue : .secondary)
                    .frame(width: 32)

                VStack(alignment: .leading, spacing: 2) {
                    Text(format.rawValue)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(format.isAvailable ? .primary : .secondary)

                    if !format.isAvailable {
                        Text("Coming soon")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }

                Spacer()

                if isSelected && format.isAvailable {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.blue)
                } else if !format.isAvailable {
                    Image(systemName: "lock.fill")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.secondarySystemGroupedBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(isSelected && format.isAvailable ? Color.blue : Color.clear, lineWidth: 2)
                    )
            )
        }
        .buttonStyle(.plain)
        .disabled(!format.isAvailable)
        .padding(.horizontal)
    }
}
