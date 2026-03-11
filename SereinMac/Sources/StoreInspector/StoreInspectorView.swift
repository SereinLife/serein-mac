import SwiftUI
import SereinCore

struct StoreInspectorView: View {
    @Environment(AppState.self) private var appState
    @State private var captureCount: Int = 0
    @State private var streamEventCount: Int = 0
    @State private var lastSyncCheck: Date?
    @State private var recentFiles: [StoreFile] = []

    struct StoreFile: Identifiable {
        let id = UUID()
        let name: String
        let path: String
        let size: Int64
        let modified: Date
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Health overview
                HStack(spacing: 16) {
                    StatCard(title: "Captures", value: "\(captureCount)", icon: "mic.fill")
                    StatCard(title: "Stream Events", value: "\(streamEventCount)", icon: "location.fill")
                    StatCard(
                        title: "Last Check",
                        value: lastSyncCheck.map { $0.formatted(.relative(presentation: .named)) } ?? "Never",
                        icon: "arrow.clockwise"
                    )
                }
                .padding(.horizontal)

                // iCloud status
                GroupBox("iCloud Store") {
                    if let root = appState.iCloudRoot {
                        VStack(alignment: .leading, spacing: 8) {
                            LabeledContent("Container") {
                                Text("iCloud.com.serein.app")
                                    .foregroundStyle(.secondary)
                            }
                            LabeledContent("Root Path") {
                                Text(root.path(percentEncoded: false))
                                    .foregroundStyle(.secondary)
                                    .textSelection(.enabled)
                                    .font(.caption)
                            }
                            LabeledContent("Status") {
                                Label("Connected", systemImage: "checkmark.circle.fill")
                                    .foregroundStyle(.green)
                            }
                        }
                    } else {
                        Label("iCloud not available", systemImage: "xmark.circle")
                            .foregroundStyle(.red)
                    }
                }
                .padding(.horizontal)

                // Recent files
                GroupBox("Recent Files") {
                    if recentFiles.isEmpty {
                        Text("No files found. Make sure the iOS app is capturing data.")
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                    } else {
                        ForEach(recentFiles) { file in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(file.name)
                                        .font(.callout)
                                    Text(file.path)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                VStack(alignment: .trailing) {
                                    Text(ByteCountFormatter.string(fromByteCount: file.size, countStyle: .file))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    Text(file.modified.formatted(.relative(presentation: .named)))
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 4)
                            Divider()
                        }
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .navigationTitle("Store Inspector")
        .toolbar {
            Button {
                refreshStore()
            } label: {
                Label("Refresh", systemImage: "arrow.clockwise")
            }
        }
        .task {
            refreshStore()
        }
    }

    private func refreshStore() {
        guard let root = appState.iCloudRoot else { return }
        lastSyncCheck = Date()

        let sereinRoot = VaultLayout.canonicalRoot(iCloudRoot: root)

        // Count captures
        let capturesDir = VaultLayout.capturesRoot(iCloudRoot: root)
        captureCount = countFiles(in: capturesDir, extension: "json")

        // Count stream events
        let streamsDir = VaultLayout.streamsRoot(iCloudRoot: root)
        streamEventCount = countFiles(in: streamsDir, extension: "json")

        // Get recent files
        recentFiles = findRecentFiles(in: sereinRoot, limit: 20)
    }

    private func countFiles(in directory: URL, extension ext: String) -> Int {
        let fm = FileManager.default
        guard let enumerator = fm.enumerator(
            at: directory,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles]
        ) else { return 0 }

        var count = 0
        for case let fileURL as URL in enumerator {
            if fileURL.pathExtension == ext {
                count += 1
            }
        }
        return count
    }

    private func findRecentFiles(in directory: URL, limit: Int) -> [StoreFile] {
        let fm = FileManager.default
        guard let enumerator = fm.enumerator(
            at: directory,
            includingPropertiesForKeys: [.isRegularFileKey, .fileSizeKey, .contentModificationDateKey],
            options: [.skipsHiddenFiles]
        ) else { return [] }

        var files: [StoreFile] = []
        for case let fileURL as URL in enumerator {
            guard let values = try? fileURL.resourceValues(
                forKeys: [.isRegularFileKey, .fileSizeKey, .contentModificationDateKey]
            ),
            values.isRegularFile == true else { continue }

            files.append(StoreFile(
                name: fileURL.lastPathComponent,
                path: fileURL.path(percentEncoded: false)
                    .replacingOccurrences(of: directory.path(percentEncoded: false), with: ""),
                size: Int64(values.fileSize ?? 0),
                modified: values.contentModificationDate ?? .distantPast
            ))
        }

        return files
            .sorted { $0.modified > $1.modified }
            .prefix(limit)
            .map { $0 }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.accentColor)
            Text(value)
                .font(.title)
                .fontWeight(.medium)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.background.secondary)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
