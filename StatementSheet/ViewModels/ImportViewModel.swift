import Foundation
import SwiftData
import UniformTypeIdentifiers

@MainActor
@Observable
final class ImportViewModel {
    var selectedFileName: String?
    var selectedFileURL: URL?
    var isImporting = false
    var isParsing = false
    var parseProgress: String = ""
    var errorMessage: String?
    var parsedResult: ParserResult?
    var savedStatement: ImportedStatement?

    private let coordinator = ParsingCoordinator()
    private var persistenceService: PersistenceService?

    func setup(modelContext: ModelContext) {
        self.persistenceService = PersistenceService(modelContext: modelContext)
    }

    func handleFileSelection(url: URL) {
        // Start accessing security-scoped resource
        guard url.startAccessingSecurityScopedResource() else {
            errorMessage = "Unable to access the selected file. Please try again."
            return
        }

        selectedFileURL = url
        selectedFileName = url.lastPathComponent
        errorMessage = nil
    }

    func parseSelectedFile() async {
        guard let url = selectedFileURL else {
            errorMessage = "No file selected."
            return
        }

        isParsing = true
        parseProgress = "Reading PDF..."
        errorMessage = nil

        do {
            // Copy to temporary location to ensure access
            let tempURL = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString + ".pdf")
            try FileManager.default.copyItem(at: url, to: tempURL)

            parseProgress = "Extracting transactions..."
            let result = try await coordinator.parse(pdfURL: tempURL)

            parseProgress = "Processing \(result.transactions.count) transactions..."

            // Clean up temp file
            try? FileManager.default.removeItem(at: tempURL)

            // Stop accessing security-scoped resource
            url.stopAccessingSecurityScopedResource()

            parsedResult = result
            parseProgress = "Done!"

            // Save to persistence
            await saveResult(result)

        } catch {
            url.stopAccessingSecurityScopedResource()
            errorMessage = error.localizedDescription
            isParsing = false
        }
    }

    private func saveResult(_ result: ParserResult) async {
        let statement = ImportedStatement(
            fileName: selectedFileName ?? "Unknown",
            accountName: result.accountName,
            statementPeriodStart: result.statementPeriodStart,
            statementPeriodEnd: result.statementPeriodEnd,
            openingBalance: result.openingBalance,
            closingBalance: result.closingBalance,
            transactionCount: result.transactions.count,
            parsingMethod: result.parsingMethod.rawValue,
            overallConfidence: result.overallConfidence,
            transactions: result.transactions
        )

        do {
            try persistenceService?.save(statement: statement)
            savedStatement = statement
        } catch {
            errorMessage = "Saved transactions but failed to save to history."
        }

        isParsing = false
    }

    func reset() {
        selectedFileName = nil
        selectedFileURL = nil
        isParsing = false
        parseProgress = ""
        errorMessage = nil
        parsedResult = nil
        savedStatement = nil
    }
}
