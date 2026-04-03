import Foundation
import SwiftData

/// Handles SwiftData operations for statement history.
@MainActor
final class PersistenceService {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func save(statement: ImportedStatement) throws {
        modelContext.insert(statement)
        try modelContext.save()
    }

    func fetchRecentStatements(limit: Int = 20) throws -> [ImportedStatement] {
        let descriptor = FetchDescriptor<ImportedStatement>(
            sortBy: [SortDescriptor(\.importDate, order: .reverse)]
        )
        let results = try modelContext.fetch(descriptor)
        return Array(results.prefix(limit))
    }

    func delete(statement: ImportedStatement) throws {
        modelContext.delete(statement)
        try modelContext.save()
    }

    func markExported(statement: ImportedStatement, format: String) throws {
        if !statement.exportedFormats.contains(format) {
            statement.exportedFormats.append(format)
            try modelContext.save()
        }
    }
}
