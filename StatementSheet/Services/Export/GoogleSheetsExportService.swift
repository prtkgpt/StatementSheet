import Foundation

/// Placeholder for Google Sheets export.
/// Future implementation will use Google Sheets API v4 with OAuth 2.0.
final class GoogleSheetsExportService: ExportService {
    let format = ExportFormat.googleSheets

    func export(statement: ImportedStatement) throws -> URL {
        // TODO: Implement Google Sheets API integration
        // The implementation would:
        // 1. Authenticate via Google Sign-In
        // 2. Create a new spreadsheet via Sheets API
        // 3. Write header row and transaction data
        // 4. Apply formatting (date columns, currency columns)
        // 5. Return the spreadsheet URL
        throw ExportError.formatNotSupported("Google Sheets")
    }
}
