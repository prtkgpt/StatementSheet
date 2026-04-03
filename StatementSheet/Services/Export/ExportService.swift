import Foundation

/// Protocol for all export services.
protocol ExportService {
    var format: ExportFormat { get }
    func export(statement: ImportedStatement) throws -> URL
}

/// Manages export operations and file naming.
final class ExportManager {
    private let services: [ExportFormat: ExportService]

    init() {
        self.services = [
            .csv: CSVExportService()
        ]
    }

    func availableFormats() -> [ExportFormat] {
        ExportFormat.allCases.filter { services[$0] != nil }
    }

    func export(statement: ImportedStatement, format: ExportFormat) throws -> URL {
        guard let service = services[format] else {
            throw ExportError.formatNotSupported(format.rawValue)
        }
        return try service.export(statement: statement)
    }
}

enum ExportError: LocalizedError {
    case formatNotSupported(String)
    case writeFailed(String)
    case noTransactions

    var errorDescription: String? {
        switch self {
        case .formatNotSupported(let format):
            return "\(format) export is not yet available."
        case .writeFailed(let detail):
            return "Failed to write export file: \(detail)"
        case .noTransactions:
            return "No transactions to export."
        }
    }
}
