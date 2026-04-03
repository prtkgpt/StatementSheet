import SwiftUI
import SwiftData

struct RecentStatementsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ImportedStatement.importDate, order: .reverse)
    private var statements: [ImportedStatement]

    var body: some View {
        Group {
            if statements.isEmpty {
                ContentUnavailableView(
                    "No Statements Yet",
                    systemImage: "doc.text",
                    description: Text("Import your first bank statement to get started.")
                )
            } else {
                List {
                    ForEach(statements, id: \.id) { statement in
                        NavigationLink {
                            StatementReviewView(statement: statement)
                        } label: {
                            RecentStatementRow(statement: statement)
                        }
                    }
                    .onDelete(perform: deleteStatements)
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle("History")
    }

    private func deleteStatements(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(statements[index])
        }
        try? modelContext.save()
    }
}

struct RecentStatementRow: View {
    let statement: ImportedStatement

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(statement.fileName)
                .font(.subheadline.weight(.medium))
                .lineLimit(1)

            HStack(spacing: 12) {
                Label("\(statement.transactionCount)", systemImage: "list.bullet")
                Label(statement.importDate, style: .date)

                if !statement.exportedFormats.isEmpty {
                    Label("Exported", systemImage: "checkmark.circle")
                        .foregroundStyle(.green)
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            if statement.displayPeriod != "Period not detected" {
                Text(statement.displayPeriod)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
    }
}
