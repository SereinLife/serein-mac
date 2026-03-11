import SwiftUI

@main
struct SereinMacApp: App {
    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(appState)
        }
        .windowStyle(.titleBar)
        .defaultSize(width: 800, height: 600)

        Settings {
            PreferencesView()
                .environment(appState)
        }
    }
}

@Observable
final class AppState: Sendable {
    let iCloudRoot: URL?
    let storeAccess: ICloudStoreAccess

    init() {
        let root = FileManager.default.url(
            forUbiquityContainerIdentifier: "iCloud.com.serein.app"
        )
        self.iCloudRoot = root
        self.storeAccess = ICloudStoreAccess(iCloudRoot: root)
    }

    var isICloudAvailable: Bool {
        iCloudRoot != nil
    }
}
