import SwiftUI

struct ICloudCheckView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "icloud")
                .font(.system(size: 48))
                .foregroundStyle(appState.isICloudAvailable ? .green : .secondary)

            Text("iCloud Connection")
                .font(.title2)
                .fontWeight(.medium)

            if appState.isICloudAvailable {
                Label("iCloud container is accessible", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)

                if let root = appState.iCloudRoot {
                    Text(root.path(percentEncoded: false))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .textSelection(.enabled)
                }
            } else {
                Label("iCloud container not found", systemImage: "xmark.circle.fill")
                    .foregroundStyle(.red)

                Text("Make sure you're signed into iCloud and the Serein iOS app has been run at least once.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(32)
    }
}
