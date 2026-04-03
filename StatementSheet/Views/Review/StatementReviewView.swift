import SwiftUI
import SwiftData

struct StatementReviewView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = ReviewViewModel()
    @State private var showExport = false
    @State private var editingTransaction: TransactionRow?

    let parserResult: ParserResult?
    let statement: ImportedStatement
    let isNewImport: Bool

    init(parserResult: ParserResult? = nil, statement: ImportedStatement, isNewImport: Bool = false) {
        self.parserResult = parserResult
        self.statement = statement
        self.isNewImport = isNewImport
    }

    var body: some View {
        VStack(spacing: 0) {
            // Summary header
            summaryHeader

            // Filter bar
            filterBar

            // Transaction list
            transactionList
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(statement.fileName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showExport = true
                } label: {
                    Label("Export", systemImage: "square.and.arrow.up")
                }
            }
        }
        .searchable(text: $viewModel.searchText, prompt: "Search transactions")
        .sheet(isPresented: $showExport) {
            NavigationStack {
                ExportView(statement: statement)
            }
        }
        .sheet(item: $editingTransaction) { txn in
            NavigationStack {
                EditTransactionView(transaction: txn) {
                    editingTransaction = nil
                }
            }
        }
        .onAppear {
            if let result = parserResult {
                viewModel.loadFromResult(result, statement: statement)
            } else {
                viewModel.loadFromStatement(statement)
            }
        }
    }

    // MARK: - Summary Header

    private var summaryHeader: some View {
        VStack(spacing: 12) {
            HStack(spacing: 16) {
                StatBadge(
                    label: "Transactions",
                    value: "\(viewModel.totalTransactions)",
                    icon: "list.bullet"
                )

                if viewModel.flaggedCount > 0 {
                    StatBadge(
                        label: "Needs Review",
                        value: "\(viewModel.flaggedCount)",
                        icon: "exclamationmark.triangle",
                        tint: .orange
                    )
                }
            }

            // Reconciliation status
            if let recon = viewModel.reconciliationStatus {
                reconciliationCard(recon)
            }

            // Period
            if statement.displayPeriod != "Period not detected" {
                HStack {
                    Image(systemName: "calendar")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(statement.displayPeriod)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
    }

    private func reconciliationCard(_ status: ReviewViewModel.ReconciliationStatus) -> some View {
        HStack(spacing: 8) {
            Image(systemName: status.isReconciled ? "checkmark.shield.fill" : "exclamationmark.shield.fill")
                .foregroundStyle(status.isReconciled ? .green : .orange)

            if status.isReconciled {
                Text("Transactions reconcile with statement balances")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text("Difference of \(status.difference, specifier: "%.2f") from closing balance")
                    .font(.caption)
                    .foregroundStyle(.orange)
            }

            Spacer()
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(.tertiarySystemGroupedBackground))
        )
    }

    // MARK: - Filter Bar

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(ReviewViewModel.FilterMode.allCases, id: \.self) { mode in
                    FilterChip(
                        title: mode.rawValue,
                        isSelected: viewModel.filterMode == mode
                    ) {
                        viewModel.filterMode = mode
                    }
                }

                Divider().frame(height: 20)

                Menu {
                    ForEach(ReviewViewModel.SortOrder.allCases, id: \.self) { order in
                        Button(order.rawValue) {
                            viewModel.sortOrder = order
                        }
                    }
                } label: {
                    Label("Sort", systemImage: "arrow.up.arrow.down")
                        .font(.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color(.tertiarySystemGroupedBackground))
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
    }

    // MARK: - Transaction List

    private var transactionList: some View {
        List {
            ForEach(viewModel.filteredTransactions, id: \.id) { txn in
                TransactionRowView(transaction: txn)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        editingTransaction = txn
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            viewModel.deleteTransaction(txn)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                    .swipeActions(edge: .leading) {
                        Button {
                            txn.isFlagged.toggle()
                        } label: {
                            Label(
                                txn.isFlagged ? "Unflag" : "Flag",
                                systemImage: txn.isFlagged ? "flag.slash" : "flag"
                            )
                        }
                        .tint(.orange)
                    }
            }

            if viewModel.filteredTransactions.isEmpty {
                ContentUnavailableView(
                    "No Transactions",
                    systemImage: "magnifyingglass",
                    description: Text(viewModel.searchText.isEmpty ? "No transactions match the selected filter." : "No results for \"\(viewModel.searchText)\"")
                )
            }
        }
        .listStyle(.plain)
    }
}
