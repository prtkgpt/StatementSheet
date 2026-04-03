import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = HomeViewModel()
    @State private var showImportFlow = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Hero section
                heroSection

                // Import button
                importButton

                // Recent statements
                if !viewModel.recentStatements.isEmpty {
                    recentSection
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("StatementSheet")
        .fullScreenCover(isPresented: $showImportFlow) {
            viewModel.loadRecent()
        } content: {
            NavigationStack {
                ImportFlowView()
            }
        }
        .onAppear {
            viewModel.setup(modelContext: modelContext)
        }
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 36))
                .foregroundStyle(.blue)

            Text("Convert bank statements\nto spreadsheets")
                .font(.title3.bold())
                .multilineTextAlignment(.center)

            Text("Import a PDF, review transactions, export to CSV.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 20)
    }

    // MARK: - Import Button

    private var importButton: some View {
        Button {
            showImportFlow = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "doc.badge.plus")
                    .font(.title3)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Import Statement")
                        .font(.headline)
                    Text("Select a PDF bank statement")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Recent Section

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent")
                    .font(.headline)
                Spacer()
                NavigationLink {
                    RecentStatementsView()
                } label: {
                    Text("See All")
                        .font(.subheadline)
                        .foregroundStyle(.blue)
                }
            }

            ForEach(viewModel.recentStatements, id: \.id) { statement in
                NavigationLink {
                    StatementReviewView(statement: statement)
                } label: {
                    RecentStatementCard(statement: statement)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct RecentStatementCard: View {
    let statement: ImportedStatement

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "doc.text.fill")
                .font(.title3)
                .foregroundStyle(.blue)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(statement.fileName)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)

                HStack(spacing: 8) {
                    Text("\(statement.transactionCount) transactions")
                    if let period = statement.statementPeriodStart {
                        Text("·")
                        Text(period, style: .date)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer()

            if !statement.exportedFormats.isEmpty {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .font(.caption)
            }

            Image(systemName: "chevron.right")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
