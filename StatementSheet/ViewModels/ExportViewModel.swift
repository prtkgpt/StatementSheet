import Foundation
import SwiftData
import Observation

@MainActor
@Observable
final class ExportViewModel {
    var selectedFormat: ExportFormat = .csv
    var exportedFileURL: URL?
    var isExporting = false
    var errorMessage: String?
    var showShareSheet = false
    var statement: ImportedStatement?

    private let exportManager = ExportManager()
    private var persistenceService: PersistenceService?

    func setup(modelContext: ModelContext) {
        self.persistenceService = PersistenceService(modelContext: modelContext)
    }

    var availableFormats: [ExportFormat] {
        ExportFormat.allCases
    }

    func export() {
        guard let statement = statement else {
            errorMessage = "No statement to export."
            return
        }

        isExporting = true
        errorMessage = nil

        do {
            let url = try exportManager.export(statement: statement, format: selectedFormat)
            exportedFileURL = url
            showShareSheet = true
            try? persistenceService?.markExported(statement: statement, format: selectedFormat.rawValue)
        } catch {
            errorMessage = error.localizedDescription
        }

        isExporting = false
    }
}
