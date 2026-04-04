import Foundation
import SwiftData
import Observation

@MainActor
@Observable
final class HomeViewModel {
    var recentStatements: [ImportedStatement] = []
    var showImporter = false
    var navigationPath: [HomeDestination] = []

    private var persistenceService: PersistenceService?

    func setup(modelContext: ModelContext) {
        self.persistenceService = PersistenceService(modelContext: modelContext)
        loadRecent()
    }

    func loadRecent() {
        guard let service = persistenceService else { return }
        do {
            recentStatements = try service.fetchRecentStatements(limit: 5)
        } catch {
            recentStatements = []
        }
    }

    func deleteStatement(_ statement: ImportedStatement) {
        guard let service = persistenceService else { return }
        do {
            try service.delete(statement: statement)
            loadRecent()
        } catch {
            // Silently fail for MVP
        }
    }
}

enum HomeDestination: Hashable {
    case importStatement
    case review(statementID: UUID)
}
