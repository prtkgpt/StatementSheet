import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct ImportFlowView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = ImportViewModel()
    @State private var showFilePicker = false

    var body: some View {
        VStack(spacing: 0) {
            if viewModel.isParsing {
                ParsingProgressView(progress: viewModel.parseProgress)
            } else if let result = viewModel.parsedResult, let statement = viewModel.savedStatement {
                StatementReviewView(
                    parserResult: result,
                    statement: statement,
                    isNewImport: true
                )
            } else {
                importSelectionView
            }
        }
        .navigationTitle("Import Statement")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
        }
        .fileImporter(
            isPresented: $showFilePicker,
            allowedContentTypes: [UTType.pdf],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                if let url = urls.first {
                    viewModel.handleFileSelection(url: url)
                }
            case .failure(let error):
                viewModel.errorMessage = error.localizedDescription
            }
        }
        .onAppear {
            viewModel.setup(modelContext: modelContext)
        }
    }

    // MARK: - Import Selection

    private var importSelectionView: some View {
        VStack(spacing: 24) {
            Spacer()

            // Icon
            VStack(spacing: 16) {
                Image(systemName: "doc.text.viewfinder")
                    .font(.system(size: 56))
                    .foregroundStyle(.blue)

                Text("Select a Bank Statement")
                    .font(.title3.bold())

                Text("Choose a PDF file from your device.\nWe'll extract transactions automatically.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            // Selected file indicator
            if let fileName = viewModel.selectedFileName {
                selectedFileCard(fileName: fileName)
            }

            Spacer()

            // Error
            if let error = viewModel.errorMessage {
                ErrorBanner(message: error)
            }

            // Buttons
            VStack(spacing: 12) {
                if viewModel.selectedFileName != nil {
                    Button {
                        Task { await viewModel.parseSelectedFile() }
                    } label: {
                        Label("Extract Transactions", systemImage: "text.viewfinder")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                }

                if viewModel.selectedFileName == nil {
                    Button {
                        showFilePicker = true
                    } label: {
                        Label("Choose PDF File", systemImage: "folder")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                } else {
                    Button {
                        showFilePicker = true
                    } label: {
                        Label("Choose Different File", systemImage: "folder")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.bordered)
                    .tint(.secondary)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
    }

    private func selectedFileCard(fileName: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "doc.text.fill")
                .foregroundStyle(.blue)
            VStack(alignment: .leading, spacing: 2) {
                Text(fileName)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)
                Text("Ready to process")
                    .font(.caption)
                    .foregroundStyle(.green)
            }
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 24)
    }
}
