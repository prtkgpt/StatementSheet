import SwiftUI

struct TransactionRowView: View {
    let transaction: TransactionRow

    var body: some View {
        HStack(spacing: 12) {
            // Type indicator
            Circle()
                .fill(typeColor)
                .frame(width: 8, height: 8)

            VStack(alignment: .leading, spacing: 4) {
                // Description
                HStack {
                    Text(transaction.desc.isEmpty ? "No description" : transaction.desc)
                        .font(.subheadline.weight(.medium))
                        .lineLimit(1)
                        .foregroundStyle(transaction.desc.isEmpty ? .secondary : .primary)

                    if transaction.isEdited {
                        Image(systemName: "pencil.circle.fill")
                            .font(.caption2)
                            .foregroundStyle(.blue)
                    }
                }

                // Date and metadata
                HStack(spacing: 6) {
                    Text(transaction.displayDate)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if transaction.isFlagged {
                        Image(systemName: "flag.fill")
                            .font(.caption2)
                            .foregroundStyle(.orange)
                    }

                    if transaction.isLowConfidence {
                        ConfidenceBadge(score: transaction.confidenceScore)
                    }
                }
            }

            Spacer()

            // Amount
            VStack(alignment: .trailing, spacing: 2) {
                Text(transaction.displayAmount)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(amountColor)

                Text(transaction.type.label)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
        .opacity(transaction.isFlagged ? 0.85 : 1.0)
        .background(
            transaction.isFlagged || transaction.isLowConfidence ?
                Color.orange.opacity(0.05) : Color.clear
        )
    }

    private var typeColor: Color {
        switch transaction.type {
        case .debit: return .red
        case .credit: return .green
        case .unknown: return .gray
        }
    }

    private var amountColor: Color {
        switch transaction.type {
        case .debit: return .red
        case .credit: return .green
        case .unknown: return .primary
        }
    }
}
