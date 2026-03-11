import Foundation
import SereinCore

/// Read-only access to the shared iCloud Serein store.
///
/// This type provides safe, read-only access to the canonical iCloud store.
/// The Mac app must never modify source captures or stream events.
final class ICloudStoreAccess: Sendable {
    let iCloudRoot: URL?

    init(iCloudRoot: URL?) {
        self.iCloudRoot = iCloudRoot
    }

    var isAvailable: Bool {
        iCloudRoot != nil
    }

    var canonicalRoot: URL? {
        guard let root = iCloudRoot else { return nil }
        return VaultLayout.canonicalRoot(iCloudRoot: root)
    }

    var capturesRoot: URL? {
        guard let root = iCloudRoot else { return nil }
        return VaultLayout.capturesRoot(iCloudRoot: root)
    }

    var streamsRoot: URL? {
        guard let root = iCloudRoot else { return nil }
        return VaultLayout.streamsRoot(iCloudRoot: root)
    }

    var derivedRoot: URL? {
        guard let root = iCloudRoot else { return nil }
        return VaultLayout.derivedRoot(iCloudRoot: root)
    }

    var objectsRoot: URL? {
        guard let root = iCloudRoot else { return nil }
        return VaultLayout.objectsRoot(iCloudRoot: root)
    }
}
