import SwiftUI

enum SidebarItem: String, CaseIterable, Identifiable {
    case dashboard = "Dashboard"
    case skills = "Skills"
    case tools = "CLI & Tools"
    case hotstore = "Hot Store"
    case settings = "Settings"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .dashboard: return "gauge.with.dots.needle.33percent"
        case .skills: return "book.closed"
        case .tools: return "wrench.and.screwdriver"
        case .hotstore: return "star.square.on.square"
        case .settings: return "gearshape"
        }
    }
}

struct ContentView: View {
    @State private var selection: SidebarItem = .dashboard
    @State private var searchText = ""
    @EnvironmentObject var scanner: AgentScanner

    var body: some View {
        NavigationSplitView {
            List(selection: $selection) {
                Section("Overview") {
                    Label(SidebarItem.dashboard.rawValue, systemImage: SidebarItem.dashboard.icon)
                        .tag(SidebarItem.dashboard)
                }

                Section("Manage") {
                    Label(SidebarItem.skills.rawValue, systemImage: SidebarItem.skills.icon)
                        .tag(SidebarItem.skills)
                    Label(SidebarItem.tools.rawValue, systemImage: SidebarItem.tools.icon)
                        .tag(SidebarItem.tools)
                }

                Section("Discover") {
                    Label(SidebarItem.hotstore.rawValue, systemImage: SidebarItem.hotstore.icon)
                        .tag(SidebarItem.hotstore)
                }

                Section {
                    Label(SidebarItem.settings.rawValue, systemImage: SidebarItem.settings.icon)
                        .tag(SidebarItem.settings)
                }
            }
            .listStyle(.sidebar)
            .frame(minWidth: 180)
            .toolbar {
                ToolbarItem {
                    Button(action: { scanner.scanAll() }) {
                        Image(systemName: "arrow.clockwise")
                    }
                    .help("Refresh all")
                }
            }
        } detail: {
            Group {
                switch selection {
                case .dashboard:
                    DashboardView()
                case .skills:
                    SkillBrowserView(searchText: $searchText)
                case .tools:
                    ToolManagerView()
                case .hotstore:
                    HotStoreView()
                case .settings:
                    SettingsView()
                }
            }
            .searchable(text: $searchText, prompt: "Search skills, tools...")
        }
    }
}
