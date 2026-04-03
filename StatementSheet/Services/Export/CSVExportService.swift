import Foundation

final class CSVExportService: ExportService {
    let format = ExportFormat.csv

    func export(statement: ImportedStatement) throws -> URL {
        guard !statement.transactions.isEmpty else {
            throw ExportError.noTransactions
        }

        let header = "Date,Description,Amount,Type,Balance,Notes"
        let rows = statement.transactions.map { txn in
            let date = txn.displayDate
            let desc = csvEscape(txn.desc)
            let amount = txn.amount.map { String(format: "%.2f", $0) } ?? ""
            let type = txn.type.label
            let balance = txn.balance.map { String(format: "%.2f", $0) } ?? ""
            let notes = csvEscape(txn.notes)
            return "\(date),\(desc),\(amount),\(type),\(balance),\(notes)"
        }

        let csvContent = ([header] + rows).joined(separator: "\n")

        let fileName = "\(statement.exportFileName).csv"
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)

        do {
            try csvContent.write(to: tempURL, atomically: true, encoding: .utf8)
        } catch {
            throw ExportError.writeFailed(error.localizedDescription)
        }

        return tempURL
    }

    private func csvEscape(_ string: String) -> String {
        if string.contains(",") || string.contains("\"") || string.contains("\n") {
            let escaped = string.replacingOccurrences(of: "\"", with: "\"\"")
            return "\"\(escaped)\""
        }
        return string
    }
}
