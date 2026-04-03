import SwiftUI

struct EditTransactionView: View {
    @Bindable var transaction: TransactionRow
    let onDismiss: () -> Void

    @State private var dateString: String = ""
    @State private var description: String = ""
    @State private var amountString: String = ""
    @State private var type: TransactionType = .unknown
    @State private var balanceString: String = ""
    @State private var notes: String = ""
    @State private var isFlagged: Bool = false

    var body: some View {
        Form {
            Section("Transaction Details") {
                LabeledContent("Date") {
                    TextField("MM/DD/YYYY", text: $dateString)
                        .multilineTextAlignment(.trailing)
                }

                LabeledContent("Description") {
                    TextField("Description", text: $description)
                        .multilineTextAlignment(.trailing)
                }

                LabeledContent("Amount") {
                    TextField("0.00", text: $amountString)
                        .multilineTextAlignment(.trailing)
                        .keyboardType(.decimalPad)
                }

                Picker("Type", selection: $type) {
                    ForEach(TransactionType.allCases, id: \.self) { t in
                        Text(t.label).tag(t)
                    }
                }

                LabeledContent("Balance") {
                    TextField("0.00", text: $balanceString)
                        .multilineTextAlignment(.trailing)
                        .keyboardType(.decimalPad)
                }
            }

            Section("Notes") {
                TextField("Add a note...", text: $notes, axis: .vertical)
                    .lineLimit(3...6)

                Toggle("Flag for Review", isOn: $isFlagged)
            }

            Section("Original Data") {
                LabeledContent("Raw Text") {
                    Text(transaction.rawDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if transaction.confidenceScore < 1.0 {
                    LabeledContent("Confidence") {
                        ConfidenceBadge(score: transaction.confidenceScore)
                    }
                }
            }
        }
        .navigationTitle("Edit Transaction")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { onDismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    applyChanges()
                    onDismiss()
                }
                .bold()
            }
        }
        .onAppear { loadValues() }
    }

    private func loadValues() {
        dateString = transaction.rawDateString
        description = transaction.desc
        amountString = transaction.amount.map { String(format: "%.2f", $0) } ?? transaction.rawAmountString
        type = transaction.type
        balanceString = transaction.balance.map { String(format: "%.2f", $0) } ?? ""
        notes = transaction.notes
        isFlagged = transaction.isFlagged
    }

    private func applyChanges() {
        transaction.desc = description
        transaction.rawDateString = dateString
        transaction.type = type
        transaction.notes = notes
        transaction.isFlagged = isFlagged
        transaction.isEdited = true

        // Parse amount
        let cleanAmount = amountString
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: ",", with: "")
            .trimmingCharacters(in: .whitespaces)
        transaction.amount = Double(cleanAmount)
        transaction.rawAmountString = amountString

        // Parse balance
        let cleanBalance = balanceString
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: ",", with: "")
            .trimmingCharacters(in: .whitespaces)
        transaction.balance = Double(cleanBalance)

        // Try to parse date
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        for format in ["MM/dd/yyyy", "MM/dd/yy", "MM-dd-yyyy", "yyyy-MM-dd"] {
            formatter.dateFormat = format
            if let date = formatter.date(from: dateString) {
                transaction.date = date
                break
            }
        }
    }
}
