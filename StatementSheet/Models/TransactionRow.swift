import Foundation
import SwiftData

@Model
final class TransactionRow {
    var id: UUID
    var date: Date?
    var rawDateString: String
    var desc: String
    var rawDescription: String
    var amount: Double?
    var rawAmountString: String
    var type: TransactionType
    var balance: Double?
    var confidenceScore: Double
    var isFlagged: Bool
    var isEdited: Bool
    var notes: String
    var sourceLineNumber: Int?

    @Relationship(inverse: \ImportedStatement.transactions)
    var statement: ImportedStatement?

    init(
        id: UUID = UUID(),
        date: Date? = nil,
        rawDateString: String = "",
        description: String = "",
        rawDescription: String = "",
        amount: Double? = nil,
        rawAmountString: String = "",
        type: TransactionType = .unknown,
        balance: Double? = nil,
        confidenceScore: Double = 1.0,
        isFlagged: Bool = false,
        isEdited: Bool = false,
        notes: String = "",
        sourceLineNumber: Int? = nil
    ) {
        self.id = id
        self.date = date
        self.rawDateString = rawDateString
        self.desc = description
        self.rawDescription = rawDescription
        self.amount = amount
        self.rawAmountString = rawAmountString
        self.type = type
        self.balance = balance
        self.confidenceScore = confidenceScore
        self.isFlagged = isFlagged
        self.isEdited = isEdited
        self.notes = notes
        self.sourceLineNumber = sourceLineNumber
    }

    var isLowConfidence: Bool {
        confidenceScore < 0.7
    }

    var displayAmount: String {
        guard let amount = amount else { return rawAmountString }
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: amount)) ?? rawAmountString
    }

    var displayDate: String {
        guard let date = date else { return rawDateString }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

enum TransactionType: String, Codable, CaseIterable {
    case debit
    case credit
    case unknown

    var label: String {
        switch self {
        case .debit: return "Debit"
        case .credit: return "Credit"
        case .unknown: return "Unknown"
        }
    }
}
