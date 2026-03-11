import SwiftUI

struct SetupCompleteView: View {
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 48))
                .foregroundStyle(.green)

            Text("You're all set")
                .font(.title2)
                .fontWeight(.medium)

            Text("Serein is configured and ready. Switch to the Store Inspector to verify your captures are syncing from iOS.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 400)
        }
        .padding(32)
    }
}
