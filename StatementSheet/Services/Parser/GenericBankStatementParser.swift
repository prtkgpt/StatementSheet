import Foundation

/// Generic parser that handles common bank statement formats.
/// Designed to be extended with bank-specific subclasses or rule sets.
final class GenericBankStatementParser: StatementParser {
    let name = "Generic Bank Statement Parser"

    // Common date formats found in bank statements
    private let dateFormats = [
        "MM/dd/yyyy", "MM/dd/yy", "MM-dd-yyyy", "MM-dd-yy",
        "dd/MM/yyyy", "dd/MM/yy", "yyyy-MM-dd",
        "MMM dd, yyyy", "MMM dd yyyy", "dd MMM yyyy",
        "M/d/yyyy", "M/d/yy", "d/M/yyyy"
    ]

    // Patterns that indicate transaction lines
    private let datePatterns: [NSRegularExpression] = {
        let patterns = [
            #"^\s*(\d{1,2}[/-]\d{1,2}[/-]\d{2,4})"#,
            #"^\s*(\d{1,2}\s+\w{3}\s+\d{2,4})"#,
            #"^\s*(\w{3}\s+\d{1,2},?\s*\d{2,4})"#
        ]
        return patterns.compactMap { try? NSRegularExpression(pattern: $0, options: []) }
    }()

    // Amount patterns
    private let amountPattern = try! NSRegularExpression(
        pattern: #"(-?\$?\s*[\d,]+\.\d{2})"#,
        options: []
    )

    func canParse(_ text: String) -> Bool {
        let lines = text.components(separatedBy: .newlines)
        let dateLineCount = lines.filter { lineStartsWithDate($0) }.count
        return dateLineCount >= 3
    }

    func parse(_ text: String) -> ParserResult {
        let lines = text.components(separatedBy: .newlines)
        var transactions: [TransactionRow] = []
        var issues: [ParseIssue] = []
        var accountName: String? = nil
        var statementStart: Date? = nil
        var statementEnd: Date? = nil
        var openingBalance: Double? = nil
        var closingBalance: Double? = nil

        // Try to detect account name and period from header
        accountName = detectAccountName(from: lines)
        (statementStart, statementEnd) = detectStatementPeriod(from: lines)
        openingBalance = detectBalance(from: lines, keywords: ["opening balance", "beginning balance", "previous balance"])
        closingBalance = detectBalance(from: lines, keywords: ["closing balance", "ending balance", "new balance"])

        // Parse transaction lines
        var lineNumber = 0
        for line in lines {
            lineNumber += 1
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            guard !trimmed.isEmpty else { continue }

            if lineStartsWithDate(trimmed) {
                let txn = parseTransactionLine(trimmed, lineNumber: lineNumber)
                if let txn = txn {
                    transactions.append(txn)
                    if txn.isFlagged {
                        issues.append(ParseIssue(
                            severity: .warning,
                            message: "Row may need review: \(txn.rawDescription.prefix(40))",
                            lineNumber: lineNumber,
                            suggestion: "Check date and amount are correct"
                        ))
                    }
                }
            }
        }

        // Detect and flag duplicates
        flagDuplicates(in: &transactions, issues: &issues)

        let confidence = calculateOverallConfidence(transactions: transactions)

        return ParserResult(
            transactions: transactions,
            accountName: accountName,
            statementPeriodStart: statementStart ?? transactions.first?.date,
            statementPeriodEnd: statementEnd ?? transactions.last?.date,
            openingBalance: openingBalance,
            closingBalance: closingBalance,
            parsingMethod: .textExtraction,
            issues: issues,
            overallConfidence: confidence
        )
    }

    // MARK: - Line Detection

    private func lineStartsWithDate(_ line: String) -> Bool {
        let range = NSRange(line.startIndex..<line.endIndex, in: line)
        return datePatterns.contains { $0.firstMatch(in: line, options: [], range: range) != nil }
    }

    // MARK: - Transaction Line Parsing

    private func parseTransactionLine(_ line: String, lineNumber: Int) -> TransactionRow? {
        var confidence = 1.0
        let rawLine = line

        // Extract date
        let (dateValue, dateString) = extractDate(from: line)
        if dateValue == nil { confidence -= 0.3 }

        // Extract amounts — find all dollar amounts in the line
        let amounts = extractAmounts(from: line)
        guard !amounts.isEmpty else { return nil }

        // Determine primary amount and type
        let (amount, amountString, txnType) = classifyAmount(amounts: amounts, line: line)

        // Extract balance (usually the last amount if there are multiple)
        let balance: Double? = amounts.count >= 2 ? amounts.last?.value : nil

        // Description is everything between date and first amount
        let description = extractDescription(from: line, dateString: dateString, amountString: amountString)

        if description.isEmpty { confidence -= 0.2 }
        if amount == nil { confidence -= 0.4 }

        let isFlagged = confidence < 0.7

        return TransactionRow(
            date: dateValue,
            rawDateString: dateString,
            description: description,
            rawDescription: rawLine,
            amount: amount,
            rawAmountString: amountString,
            type: txnType,
            balance: balance,
            confidenceScore: max(0, confidence),
            isFlagged: isFlagged,
            sourceLineNumber: lineNumber
        )
    }

    // MARK: - Date Extraction

    private func extractDate(from line: String) -> (Date?, String) {
        for pattern in datePatterns {
            let range = NSRange(line.startIndex..<line.endIndex, in: line)
            if let match = pattern.firstMatch(in: line, options: [], range: range) {
                let matchRange = Range(match.range(at: 1), in: line) ?? Range(match.range, in: line)
                if let matchRange = matchRange {
                    let dateStr = String(line[matchRange]).trimmingCharacters(in: .whitespaces)
                    if let date = parseDate(dateStr) {
                        return (date, dateStr)
                    }
                    return (nil, dateStr)
                }
            }
        }
        return (nil, "")
    }

    private func parseDate(_ string: String) -> Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        for format in dateFormats {
            formatter.dateFormat = format
            if let date = formatter.date(from: string) {
                return date
            }
        }
        return nil
    }

    // MARK: - Amount Extraction

    private struct AmountMatch {
        let value: Double
        let raw: String
        let range: Range<String.Index>
    }

    private func extractAmounts(from line: String) -> [AmountMatch] {
        let nsRange = NSRange(line.startIndex..<line.endIndex, in: line)
        let matches = amountPattern.matches(in: line, options: [], range: nsRange)
        return matches.compactMap { match in
            guard let range = Range(match.range(at: 1), in: line) else { return nil }
            let raw = String(line[range])
            let cleaned = raw
                .replacingOccurrences(of: "$", with: "")
                .replacingOccurrences(of: ",", with: "")
                .replacingOccurrences(of: " ", with: "")
                .trimmingCharacters(in: .whitespaces)
            guard let value = Double(cleaned) else { return nil }
            return AmountMatch(value: value, raw: raw, range: range)
        }
    }

    private func classifyAmount(amounts: [AmountMatch], line: String) -> (Double?, String, TransactionType) {
        let lowered = line.lowercased()

        // If there are debit/credit columns (2+ amounts), first is usually debit or credit
        if amounts.count >= 2 {
            let first = amounts[0]
            let second = amounts[1]

            // Heuristic: if one is negative, that's the debit
            if first.value < 0 {
                return (abs(first.value), first.raw, .debit)
            }
            if second.value < 0 {
                return (abs(second.value), second.raw, .debit)
            }

            // Otherwise assume first amount column is the transaction amount
            return (first.value, first.raw, .unknown)
        }

        // Single amount — try to detect type from keywords
        let amount = amounts[0]
        let type: TransactionType
        if lowered.contains("debit") || lowered.contains("withdrawal") || lowered.contains("payment") || amount.value < 0 {
            type = .debit
        } else if lowered.contains("credit") || lowered.contains("deposit") {
            type = .credit
        } else {
            type = .unknown
        }

        return (abs(amount.value), amount.raw, type)
    }

    // MARK: - Description Extraction

    private func extractDescription(from line: String, dateString: String, amountString: String) -> String {
        var desc = line

        // Remove the date portion from the start
        if !dateString.isEmpty, let range = desc.range(of: dateString) {
            desc = String(desc[range.upperBound...])
        }

        // Remove amount portions
        if !amountString.isEmpty, let range = desc.range(of: amountString) {
            desc = String(desc[desc.startIndex..<range.lowerBound])
        }

        // Clean up
        desc = desc.trimmingCharacters(in: .whitespaces)
        // Collapse multiple spaces
        while desc.contains("  ") {
            desc = desc.replacingOccurrences(of: "  ", with: " ")
        }
        return desc
    }

    // MARK: - Metadata Detection

    private func detectAccountName(from lines: [String]) -> String? {
        let keywords = ["account", "acct", "account number", "account name"]
        for line in lines.prefix(20) {
            let lowered = line.lowercased()
            for keyword in keywords {
                if lowered.contains(keyword) {
                    let cleaned = line.trimmingCharacters(in: .whitespaces)
                    if cleaned.count < 100 && cleaned.count > 5 {
                        // Try to extract the value after the keyword
                        if let colonRange = cleaned.range(of: ":") {
                            return String(cleaned[colonRange.upperBound...]).trimmingCharacters(in: .whitespaces)
                        }
                        return cleaned
                    }
                }
            }
        }
        return nil
    }

    private func detectStatementPeriod(from lines: [String]) -> (Date?, Date?) {
        let periodKeywords = ["statement period", "period:", "from", "through", "statement date"]
        for line in lines.prefix(25) {
            let lowered = line.lowercased()
            for keyword in periodKeywords {
                if lowered.contains(keyword) {
                    let dates = extractAllDates(from: line)
                    if dates.count >= 2 {
                        return (dates[0], dates[1])
                    } else if dates.count == 1 {
                        return (dates[0], nil)
                    }
                }
            }
        }
        return (nil, nil)
    }

    private func detectBalance(from lines: [String], keywords: [String]) -> Double? {
        for line in lines {
            let lowered = line.lowercased()
            for keyword in keywords {
                if lowered.contains(keyword) {
                    let amounts = extractAmounts(from: line)
                    return amounts.first?.value
                }
            }
        }
        return nil
    }

    private func extractAllDates(from line: String) -> [Date] {
        var dates: [Date] = []
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")

        // Try various date patterns in the text
        let patterns = [
            #"\d{1,2}[/-]\d{1,2}[/-]\d{2,4}"#,
            #"\w{3,9}\s+\d{1,2},?\s*\d{4}"#,
            #"\d{1,2}\s+\w{3,9}\s+\d{4}"#
        ]

        for patternStr in patterns {
            guard let regex = try? NSRegularExpression(pattern: patternStr) else { continue }
            let nsRange = NSRange(line.startIndex..<line.endIndex, in: line)
            let matches = regex.matches(in: line, options: [], range: nsRange)
            for match in matches {
                guard let range = Range(match.range, in: line) else { continue }
                let dateStr = String(line[range])
                if let date = parseDate(dateStr) {
                    dates.append(date)
                }
            }
        }
        return dates
    }

    // MARK: - Duplicate Detection

    private func flagDuplicates(in transactions: inout [TransactionRow], issues: inout [ParseIssue]) {
        var seen: [String: Int] = [:]
        for (index, txn) in transactions.enumerated() {
            let key = "\(txn.rawDateString)|\(txn.amount ?? 0)|\(txn.desc)"
            if let firstIndex = seen[key] {
                transactions[index].isFlagged = true
                transactions[index].notes = "Possible duplicate of row \(firstIndex + 1)"
                issues.append(ParseIssue(
                    severity: .warning,
                    message: "Possible duplicate transaction detected",
                    lineNumber: txn.sourceLineNumber,
                    suggestion: "Compare with a similar transaction and delete if duplicate"
                ))
            } else {
                seen[key] = index
            }
        }
    }

    // MARK: - Confidence

    private func calculateOverallConfidence(transactions: [TransactionRow]) -> Double {
        guard !transactions.isEmpty else { return 0 }
        let total = transactions.reduce(0.0) { $0 + $1.confidenceScore }
        return total / Double(transactions.count)
    }
}
