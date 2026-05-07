import SwiftUI

struct ToolManagerView: View {
    @EnvironmentObject var scanner: AgentScanner
    @State private var selectedTab = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("CLI & Tools")
                    .font(.largeTitle.bold())
                Spacer()
            }
            .padding(24)
            .padding(.bottom, 0)

            // Tab selector
            HStack(spacing: 0) {
                tabButton("CLI Tools", tab: 0, icon: "terminal")
                tabButton("MCP Servers", tab: 1, icon: "server.rack")
                tabButton("Plugins", tab: 2, icon: "puzzlepiece")
                Spacer()
            }
            .padding(.horizontal, 24)

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    switch selectedTab {
                    case 0: cliSection
                    case 1: mcpSection
                    case 2: pluginSection
                    default: EmptyView()
                    }
                }
                .padding(24)
            }
        }
    }

    func tabButton(_ title: String, tab: Int, icon: String) -> some View {
        Button(action: { selectedTab = tab }) {
            Label(title, systemImage: icon)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
        }
        .buttonStyle(.plain)
        .background(selectedTab == tab ? Color.accentColor.opacity(0.12) : Color.clear)
        .cornerRadius(6)
    }

    // MARK: - CLI Tools
    var cliSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Installed CLI Tools")
                .font(.title2.bold())

            if scanner.cliTools.isEmpty {
                Text("No CLI tools detected.")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(scanner.cliTools) { tool in
                    HStack(spacing: 16) {
                        Image(systemName: "terminal")
                            .font(.title2)
                            .foregroundStyle(.orange)
                            .frame(width: 32)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(tool.name)
                                .font(.headline)
                            Text(tool.path)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Text(tool.version)
                            .font(.caption.monospaced())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.blue.opacity(0.1))
                            .cornerRadius(4)

                        Button(action: {
                            let url = URL(fileURLWithPath: (tool.path as NSString).deletingLastPathComponent)
                            NSWorkspace.shared.open(url)
                        }) {
                            Image(systemName: "folder")
                        }
                        .buttonStyle(.borderless)
                    }
                    .padding(12)
                    .background(.background)
                    .cornerRadius(8)
                    .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
                }
            }
        }
    }

    // MARK: - MCP Servers
    var mcpSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("MCP Servers")
                .font(.title2.bold())

            ForEach(AgentType.allCases) { agent in
                let agentMCPs = scanner.mcpServers.filter { $0.agent == agent }
                if !agentMCPs.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(agent.rawValue)
                            .font(.headline)
                            .foregroundStyle(.secondary)

                        ForEach(agentMCPs) { mcp in
                            MCPRow(mcp: mcp)
                        }
                    }
                }
            }

            if scanner.mcpServers.isEmpty {
                Text("No MCP servers configured.")
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Plugins
    var pluginSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Plugins & Extensions")
                .font(.title2.bold())

            ForEach(AgentType.allCases) { agent in
                let agentPlugins = scanner.plugins.filter { $0.agent == agent }
                if !agentPlugins.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(agent.rawValue)
                            .font(.headline)
                            .foregroundStyle(.secondary)

                        ForEach(agentPlugins) { plugin in
                            HStack(spacing: 12) {
                                Image(systemName: "puzzlepiece")
                                    .foregroundStyle(plugin.enabled ? .green : .gray)
                                    .frame(width: 20)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(plugin.name)
                                        .font(.subheadline.weight(.medium))
                                    Text(plugin.source)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                        .truncationMode(.middle)
                                }

                                Spacer()

                                Text(plugin.enabled ? "Enabled" : "Disabled")
                                    .font(.caption)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(plugin.enabled ? Color.green.opacity(0.12) : Color.gray.opacity(0.12))
                                    .cornerRadius(4)
                            }
                            .padding(10)
                            .background(.background)
                            .cornerRadius(6)
                        }
                    }
                }
            }

            if scanner.plugins.isEmpty {
                Text("No plugins detected.")
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct MCPRow: View {
    let mcp: MCPServer

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "server.rack")
                .foregroundStyle(.blue)
                .frame(width: 20)

            VStack(alignment: .leading, spacing: 2) {
                Text(mcp.name)
                    .font(.subheadline.weight(.medium))
                Text(mcp.displayCommand)
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Spacer()

            Button(action: {
                NSWorkspace.shared.open(URL(fileURLWithPath: (mcp.source as NSString).deletingLastPathComponent))
            }) {
                Image(systemName: "folder")
            }
            .buttonStyle(.borderless)
            .help("Open config file")
        }
        .padding(10)
        .background(.background)
        .cornerRadius(6)
    }
}
