import SwiftUI

struct ContentView: View {
    @Environment(AppState.self) private var appState
    @State private var selectedTab: SidebarTab = .setup

    enum SidebarTab: String, CaseIterable, Identifiable {
        case setup = "Setup"
        case inspector = "Store Inspector"

        var id: String { rawValue }

        var icon: String {
            switch self {
            case .setup: "gearshape"
            case .inspector: "archivebox"
            }
        }
    }

    var body: some View {
        NavigationSplitView {
            List(SidebarTab.allCases, selection: $selectedTab) { tab in
                Label(tab.rawValue, systemImage: tab.icon)
                    .tag(tab)
            }
            .navigationTitle("Serein")
            .listStyle(.sidebar)
        } detail: {
            switch selectedTab {
            case .setup:
                SetupWizardView()
            case .inspector:
                StoreInspectorView()
            }
        }
    }
}
