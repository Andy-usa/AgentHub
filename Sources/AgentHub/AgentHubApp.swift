import SwiftUI

@main
struct AgentHubApp: App {
    @StateObject private var scanner = AgentScanner()
    @StateObject private var hotStore = HotStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(scanner)
                .environmentObject(hotStore)
                .frame(minWidth: 960, minHeight: 640)
                .onAppear { scanner.scanAll() }
        }
        .windowStyle(.automatic)
        .defaultSize(width: 1100, height: 720)

        MenuBarExtra("AgentHub", systemImage: "square.stack.3d.up") {
            MenuBarView()
                .environmentObject(scanner)
        }
    }
}

struct MenuBarView: View {
    @EnvironmentObject var scanner: AgentScanner

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("AgentHub").font(.headline)
            Divider()
            ForEach(AgentType.allCases) { agent in
                let count = scanner.skills.filter { $0.agent == agent }.count
                Label("\(agent.rawValue): \(count) skills", systemImage: agent.icon)
            }
            Divider()
            Button("Open AgentHub") {
                NSApp.activate(ignoringOtherApps: true)
                if let window = NSApp.windows.first(where: { $0.title.contains("AgentHub") || $0.isKeyWindow }) {
                    window.makeKeyAndOrderFront(nil)
                }
            }
            Button("Refresh") { scanner.scanAll() }
            Divider()
            Button("Quit") { NSApp.terminate(nil) }
        }
        .padding(8)
    }
}
