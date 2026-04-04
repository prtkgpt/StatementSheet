import Foundation
import PDFKit

/// Protocol for all statement parsers. Extensible for bank-specific implementations.
protocol StatementParser {
    var name: String { get }
    func canParse(_ text: String) -> Bool
    func parse(_ text: String) -> ParserResult
}

/// Coordinates parsing strategy: tries text extraction first, falls back to OCR.
final class ParsingCoordinator {
    private let textParser: GenericBankStatementParser
    private let ocrParser: OCRStatementParser

    init() {
        self.textParser = GenericBankStatementParser()
        self.ocrParser = OCRStatementParser()
    }

    func parse(pdfURL: URL) async throws -> ParserResult {
        guard let document = PDFDocument(url: pdfURL) else {
            throw ParsingError.invalidPDF
        }

        let extractedText = extractText(from: document)

        // If we got meaningful text, use text parser
        if extractedText.count > 100 {
            let result = textParser.parse(extractedText)
            if !result.transactions.isEmpty {
                return result
            }
        }

        // Fall back to OCR
        let ocrText = try await ocrParser.extractTextViaOCR(from: document)
        if ocrText.count > 50 {
            let result = textParser.parse(ocrText)
            // Re-wrap as OCR result with lower confidence
            let adjusted = ParserResult(
                transactions: result.transactions.map { txn in
                    txn.confidenceScore = min(txn.confidenceScore, 0.7)
                    return txn
                },
                accountName: result.accountName,
                statementPeriodStart: result.statementPeriodStart,
                statementPeriodEnd: result.statementPeriodEnd,
                openingBalance: result.openingBalance,
                closingBalance: result.closingBalance,
                parsingMethod: .ocr,
                issues: result.issues + [ParseIssue(severity: .info, message: "Parsed via OCR — review results carefully", lineNumber: nil, suggestion: nil)],
                overallConfidence: result.overallConfidence * 0.7
            )
            if !adjusted.transactions.isEmpty {
                return adjusted
            }
        }

        throw ParsingError.noTransactionsFound
    }

    private func extractText(from document: PDFDocument) -> String {
        var fullText = ""
        for i in 0..<document.pageCount {
            if let page = document.page(at: i), let text = page.string {
                fullText += text + "\n"
            }
        }
        return fullText
    }
}

enum ParsingError: LocalizedError {
    case invalidPDF
    case noTransactionsFound
    case ocrFailed(String)
    case accessDenied

    var errorDescription: String? {
        switch self {
        case .invalidPDF:
            return "This file doesn't appear to be a valid PDF."
        case .noTransactionsFound:
            return "No transactions could be found in this statement."
        case .ocrFailed(let detail):
            return "OCR processing failed: \(detail)"
        case .accessDenied:
            return "Unable to access the selected file."
        }
    }
}
