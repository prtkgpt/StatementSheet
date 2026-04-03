import Foundation
import SwiftData

@Model
final class ImportedStatement {
    var id: UUID
    var fileName: String
    var importDate: Date
    var accountName: String?
    var statementPeriodStart: Date?
    var statementPeriodEnd: Date?
    var openingBalance: Double?
    var closingBalance: Double?
    var transactionCount: Int
    var exportedFormats: [String]
    var parsingMethod: String
    var overallConfidence: Double

    @Relationship(deleteRule: .cascade)
    var transactions: [TransactionRow]

    init(
        id: UUID = UUID(),
        fileName: String,
        importDate: Date = Date(),
        accountName: String? = nil,
        statementPeriodStart: Date? = nil,
        statementPeriodEnd: Date? = nil,
        openingBalance: Double? = nil,
        closingBalance: Double? = nil,
        transactionCount: Int = 0,
        exportedFormats: [String] = [],
        parsingMethod: String = "text",
        overallConfidence: Double = 1.0,
        transactions: [TransactionRow] = []
    ) {
        self.id = id
        self.fileName = fileName
        self.importDate = importDate
        self.accountName = accountName
        self.statementPeriodStart = statementPeriodStart
        self.statementPeriodEnd = statementPeriodEnd
        self.openingBalance = openingBalance
        self.closingBalance = closingBalance
        self.transactionCount = transactionCount
        self.exportedFormats = exportedFormats
        self.parsingMethod = parsingMethod
        self.overallConfidence = overallConfidence
        self.transactions = transactions
    }

    var displayPeriod: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        if let start = statementPeriodStart, let end = statementPeriodEnd {
            return "\(formatter.string(from: start)) – \(formatter.string(from: end))"
        } else if let start = statementPeriodStart {
            return "From \(formatter.string(from: start))"
        }
        return "Period not detected"
    }

    var exportFileName: String {
        let sanitized = (accountName ?? "statement")
            .replacingOccurrences(of: " ", with: "_")
            .lowercased()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy_MM"
        let period = statementPeriodStart.map { formatter.string(from: $0) } ?? "unknown"
        return "\(sanitized)_\(period)_transactions"
    }
}
