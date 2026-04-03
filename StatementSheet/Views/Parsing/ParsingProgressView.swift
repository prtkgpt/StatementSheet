import SwiftUI

struct ParsingProgressView: View {
    let progress: String

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            ProgressView()
                .scaleEffect(1.5)
                .padding(.bottom, 8)

            Text("Processing Statement")
                .font(.title3.bold())

            Text(progress)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .animation(.easeInOut, value: progress)

            Text("Extracting transactions from your PDF.\nThis happens entirely on your device.")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .padding(.top, 8)

            Spacer()
        }
        .padding()
    }
}
