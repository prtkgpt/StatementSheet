import SwiftUI
import SwiftData

@main
struct StatementSheetApp: App {
    let modelContainer: ModelContainer

    init() {
        do {
            let schema = Schema([ImportedStatement.self, TransactionRow.self])
            let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            modelContainer = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Failed to initialize SwiftData: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(modelContainer)
    }
}
