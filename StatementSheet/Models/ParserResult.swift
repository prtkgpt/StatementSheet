import Foundation

struct ParserResult {
    let transactions: [TransactionRow]
    let accountName: String?
    let statementPeriodStart: Date?
    let statementPeriodEnd: Date?
    let openingBalance: Double?
    let closingBalance: Double?
    let parsingMethod: ParsingMethod
    let issues: [ParseIssue]
    let overallConfidence: Double

    var hasIssues: Bool { !issues.isEmpty }
    var flaggedCount: Int { transactions.filter { $0.isFlagged }.count }
}

enum ParsingMethod: String {
    case textExtraction = "text"
    case ocr = "ocr"
    case hybrid = "hybrid"
}

struct ParseIssue: Identifiable {
    let id = UUID()
    let severity: IssueSeverity
    let message: String
    let lineNumber: Int?
    let suggestion: String?
}

enum IssueSeverity {
    case warning
    case error
    case info
}

enum ExportFormat: String, CaseIterable, Identifiable {
    case csv = "CSV"
    case xlsx = "Excel (XLSX)"
    case googleSheets = "Google Sheets"

    var id: String { rawValue }

    var fileExtension: String {
        switch self {
        case .csv: return "csv"
        case .xlsx: return "xlsx"
        case .googleSheets: return ""
        }
    }

    var isAvailable: Bool {
        switch self {
        case .csv: return true
        case .xlsx, .googleSheets: return false
        }
    }

    var icon: String {
        switch self {
        case .csv: return "tablecells"
        case .xlsx: return "doc.richtext"
        case .googleSheets: return "link"
        }
    }
}
