import Foundation
import SwiftData
import Observation

@MainActor
@Observable
final class ReviewViewModel {
    var transactions: [TransactionRow] = []
    var statement: ImportedStatement?
    var searchText = ""
    var filterMode: FilterMode = .all
    var sortOrder: SortOrder = .dateAscending

    var issues: [ParseIssue] = []
    var showExport = false

    // Reconciliation
    var reconciliationStatus: ReconciliationStatus?

    enum FilterMode: String, CaseIterable {
        case all = "All"
        case flagged = "Flagged"
        case debits = "Debits"
        case credits = "Credits"
    }

    enum SortOrder: String, CaseIterable {
        case dateAscending = "Date ↑"
        case dateDescending = "Date ↓"
        case amountAscending = "Amount ↑"
        case amountDescending = "Amount ↓"
    }

    struct ReconciliationStatus {
        let openingBalance: Double
        let closingBalance: Double
        let calculatedClosing: Double
        let isReconciled: Bool
        let difference: Double
    }

    var filteredTransactions: [TransactionRow] {
        var result = transactions

        // Search filter
        if !searchText.isEmpty {
            result = result.filter {
                $0.desc.localizedCaseInsensitiveContains(searchText) ||
                $0.rawDescription.localizedCaseInsensitiveContains(searchText) ||
                $0.displayDate.localizedCaseInsensitiveContains(searchText) ||
                $0.displayAmount.localizedCaseInsensitiveContains(searchText)
            }
        }

        // Type filter
        switch filterMode {
        case .all: break
        case .flagged: result = result.filter { $0.isFlagged || $0.isLowConfidence }
        case .debits: result = result.filter { $0.type == .debit }
        case .credits: result = result.filter { $0.type == .credit }
        }

        // Sort
        switch sortOrder {
        case .dateAscending:
            result.sort { ($0.date ?? .distantPast) < ($1.date ?? .distantPast) }
        case .dateDescending:
            result.sort { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }
        case .amountAscending:
            result.sort { ($0.amount ?? 0) < ($1.amount ?? 0) }
        case .amountDescending:
            result.sort { ($0.amount ?? 0) > ($1.amount ?? 0) }
        }

        return result
    }

    var totalTransactions: Int { transactions.count }
    var flaggedCount: Int { transactions.filter { $0.isFlagged || $0.isLowConfidence }.count }
    var totalDebits: Double { transactions.filter { $0.type == .debit }.compactMap(\.amount).reduce(0, +) }
    var totalCredits: Double { transactions.filter { $0.type == .credit }.compactMap(\.amount).reduce(0, +) }

    func loadFromResult(_ result: ParserResult, statement: ImportedStatement?) {
        self.transactions = result.transactions
        self.statement = statement
        self.issues = result.issues
        attemptReconciliation(result: result)
    }

    func loadFromStatement(_ statement: ImportedStatement) {
        self.statement = statement
        self.transactions = statement.transactions
    }

    func deleteTransaction(_ txn: TransactionRow) {
        transactions.removeAll { $0.id == txn.id }
        statement?.transactions.removeAll { $0.id == txn.id }
        statement?.transactionCount = transactions.count
    }

    func deleteTransactions(at offsets: IndexSet) {
        let toDelete = offsets.map { filteredTransactions[$0] }
        for txn in toDelete {
            deleteTransaction(txn)
        }
    }

    private func attemptReconciliation(result: ParserResult) {
        guard let opening = result.openingBalance,
              let closing = result.closingBalance else { return }

        let debits = transactions.filter { $0.type == .debit }.compactMap(\.amount).reduce(0, +)
        let credits = transactions.filter { $0.type == .credit }.compactMap(\.amount).reduce(0, +)
        let calculated = opening + credits - debits
        let diff = abs(calculated - closing)
        let reconciled = diff < 0.01

        reconciliationStatus = ReconciliationStatus(
            openingBalance: opening,
            closingBalance: closing,
            calculatedClosing: calculated,
            isReconciled: reconciled,
            difference: diff
        )
    }
}
