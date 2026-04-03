import Foundation

/// Placeholder for XLSX export. Structured for easy implementation with a library like xlsxwriter.
/// For MVP, this returns a not-supported error. The architecture is ready for drop-in implementation.
final class XLSXExportService: ExportService {
    let format = ExportFormat.xlsx

    func export(statement: ImportedStatement) throws -> URL {
        // TODO: Implement using a Swift XLSX library (e.g., xlsxwriter or CoreXLSX)
        // The implementation would:
        // 1. Create a workbook
        // 2. Add a worksheet named after the account
        // 3. Write headers with formatting
        // 4. Write transaction rows with date/currency formatting
        // 5. Add auto-filter on the header row
        // 6. Write summary row with totals
        throw ExportError.formatNotSupported("Excel (XLSX)")
    }
}
