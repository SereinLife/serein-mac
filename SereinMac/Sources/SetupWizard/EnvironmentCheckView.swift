import SwiftUI

struct EnvironmentCheckView: View {
    @State private var checks: [EnvironmentCheck] = []
    @State private var isChecking = false

    struct EnvironmentCheck: Identifiable {
        let id = UUID()
        let name: String
        let status: Status
        let detail: String

        enum Status {
            case pass, warn, fail
        }
    }

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "stethoscope")
                .font(.system(size: 48))
                .foregroundColor(.accentColor)

            Text("Environment Check")
                .font(.title2)
                .fontWeight(.medium)

            Text("Verifying your system is ready.")
                .font(.callout)
                .foregroundStyle(.secondary)

            if checks.isEmpty && !isChecking {
                Button("Run Checks") {
                    runChecks()
                }
                .buttonStyle(.borderedProminent)
            } else if isChecking {
                ProgressView("Checking...")
            } else {
                VStack(spacing: 8) {
                    ForEach(checks) { check in
                        HStack {
                            Image(systemName: iconForStatus(check.status))
                                .foregroundStyle(colorForStatus(check.status))
                            VStack(alignment: .leading) {
                                Text(check.name)
                                    .font(.callout)
                                Text(check.detail)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                        .padding(.vertical, 4)
                    }
                }
                .frame(maxWidth: 400)

                Button("Re-run") {
                    runChecks()
                }
            }
        }
        .padding(32)
    }

    private func iconForStatus(_ status: EnvironmentCheck.Status) -> String {
        switch status {
        case .pass: "checkmark.circle.fill"
        case .warn: "exclamationmark.triangle.fill"
        case .fail: "xmark.circle.fill"
        }
    }

    private func colorForStatus(_ status: EnvironmentCheck.Status) -> Color {
        switch status {
        case .pass: .green
        case .warn: .orange
        case .fail: .red
        }
    }

    private func runChecks() {
        isChecking = true
        checks = []

        Task {
            var results: [EnvironmentCheck] = []

            // Check macOS version
            let version = ProcessInfo.processInfo.operatingSystemVersion
            results.append(EnvironmentCheck(
                name: "macOS Version",
                status: version.majorVersion >= 15 ? .pass : .fail,
                detail: "\(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
            ))

            // Check iCloud
            let iCloudAvailable = FileManager.default.url(
                forUbiquityContainerIdentifier: "iCloud.com.serein.app"
            ) != nil
            results.append(EnvironmentCheck(
                name: "iCloud Container",
                status: iCloudAvailable ? .pass : .fail,
                detail: iCloudAvailable ? "Accessible" : "Not found — is iCloud enabled?"
            ))

            // Check disk space
            let freeSpace = try? FileManager.default.attributesOfFileSystem(
                forPath: NSHomeDirectory()
            )[.systemFreeSize] as? Int64
            let freeGB = (freeSpace ?? 0) / (1024 * 1024 * 1024)
            results.append(EnvironmentCheck(
                name: "Disk Space",
                status: freeGB > 10 ? .pass : (freeGB > 2 ? .warn : .fail),
                detail: "\(freeGB) GB free"
            ))

            checks = results
            isChecking = false
        }
    }
}
