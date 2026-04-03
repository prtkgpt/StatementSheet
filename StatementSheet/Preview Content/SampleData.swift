import Foundation

/// Sample data for SwiftUI previews and development testing.
enum SampleData {
    static let transactions: [TransactionRow] = [
        TransactionRow(
            date: date("2024-01-03"),
            rawDateString: "01/03/2024",
            description: "STRIPE TRANSFER",
            rawDescription: "01/03/2024 STRIPE TRANSFER 2,450.00 12,450.00",
            amount: 2450.00,
            rawAmountString: "2,450.00",
            type: .credit,
            balance: 12450.00,
            confidenceScore: 0.95
        ),
        TransactionRow(
            date: date("2024-01-05"),
            rawDateString: "01/05/2024",
            description: "COMCAST BUSINESS INTERNET",
            rawDescription: "01/05/2024 COMCAST BUSINESS INTERNET -189.99 12,260.01",
            amount: 189.99,
            rawAmountString: "189.99",
            type: .debit,
            balance: 12260.01,
            confidenceScore: 0.98
        ),
        TransactionRow(
            date: date("2024-01-08"),
            rawDateString: "01/08/2024",
            description: "OFFICE DEPOT #1234",
            rawDescription: "01/08/2024 OFFICE DEPOT #1234 -67.42 12,192.59",
            amount: 67.42,
            rawAmountString: "67.42",
            type: .debit,
            balance: 12192.59,
            confidenceScore: 0.92
        ),
        TransactionRow(
            date: date("2024-01-10"),
            rawDateString: "01/10/2024",
            description: "CLIENT PAYMENT - ACME CORP",
            rawDescription: "01/10/2024 CLIENT PAYMENT - ACME CORP 5,000.00 17,192.59",
            amount: 5000.00,
            rawAmountString: "5,000.00",
            type: .credit,
            balance: 17192.59,
            confidenceScore: 0.97
        ),
        TransactionRow(
            date: date("2024-01-12"),
            rawDateString: "01/12/2024",
            description: "GUSTO PAYROLL",
            rawDescription: "01/12/2024 GUSTO PAYROLL -3,200.00 13,992.59",
            amount: 3200.00,
            rawAmountString: "3,200.00",
            type: .debit,
            balance: 13992.59,
            confidenceScore: 0.96
        ),
        TransactionRow(
            date: nil,
            rawDateString: "01/15/24",
            description: "CHCK #1042",
            rawDescription: "01/15/24 CHCK #1042 450.00",
            amount: 450.00,
            rawAmountString: "450.00",
            type: .unknown,
            confidenceScore: 0.45,
            isFlagged: true,
            notes: "Could not determine debit/credit"
        ),
        TransactionRow(
            date: date("2024-01-18"),
            rawDateString: "01/18/2024",
            description: "AMAZON WEB SERVICES",
            rawDescription: "01/18/2024 AMAZON WEB SERVICES -124.67 13,417.92",
            amount: 124.67,
            rawAmountString: "124.67",
            type: .debit,
            balance: 13417.92,
            confidenceScore: 0.94
        ),
    ]

    static let statement: ImportedStatement = {
        let stmt = ImportedStatement(
            fileName: "Chase_Business_Jan2024.pdf",
            accountName: "Chase Business Checking ****4521",
            statementPeriodStart: date("2024-01-01"),
            statementPeriodEnd: date("2024-01-31"),
            openingBalance: 10000.00,
            closingBalance: 13417.92,
            transactionCount: 7,
            parsingMethod: "text",
            overallConfidence: 0.88,
            transactions: transactions
        )
        return stmt
    }()

    static func date(_ string: String) -> Date {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.date(from: string) ?? Date()
    }

    /// Sample bank statement text for parser testing
    static let sampleStatementText = """
    CHASE BUSINESS CHECKING
    Account Number: ****4521
    Statement Period: 01/01/2024 - 01/31/2024

    Opening Balance: $10,000.00

    Date        Description                     Debit       Credit      Balance
    01/03/2024  STRIPE TRANSFER                             2,450.00    12,450.00
    01/05/2024  COMCAST BUSINESS INTERNET       189.99                  12,260.01
    01/08/2024  OFFICE DEPOT #1234              67.42                   12,192.59
    01/10/2024  CLIENT PAYMENT - ACME CORP                  5,000.00    17,192.59
    01/12/2024  GUSTO PAYROLL                   3,200.00                13,992.59
    01/15/2024  CHECK #1042                     450.00                  13,542.59
    01/18/2024  AMAZON WEB SERVICES             124.67                  13,417.92

    Closing Balance: $13,417.92
    """
}
