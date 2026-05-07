import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var scanner: AgentScanner

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("AgentHub Dashboard")
                            .font(.largeTitle.bold())
                        Text("Manage all your AI coding agents in one place")
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if scanner.isScanning {
                        ProgressView()
                            .controlSize(.small)
                        Text("Scanning...")
                            .foregroundStyle(.secondary)
                    }
                }

                // Agent Cards
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                    ForEach(AgentType.allCases) { agent in
                        AgentCard(agent: agent)
                    }
                }

                // Summary Stats
                HStack(spacing: 20) {
                    StatBox(title: "Total Skills", value: "\(scanner.skills.count)", icon: "book.closed", color: .purple)
                    StatBox(title: "MCP Servers", value: "\(scanner.mcpServers.count)", icon: "server.rack", color: .blue)
                    StatBox(title: "Plugins", value: "\(scanner.plugins.count)", icon: "puzzlepiece", color: .green)
                    StatBox(title: "CLI Tools", value: "\(scanner.cliTools.count)", icon: "terminal", color: .orange)
                }

                // Recent Skills
                VStack(alignment: .leading, spacing: 12) {
                    Text("Recently Modified Skills")
                        .font(.title2.bold())

                    let recent = scanner.skills.sorted { $0.modifiedDate > $1.modifiedDate }.prefix(8)
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        ForEach(Array(recent)) { skill in
                            RecentSkillRow(skill: skill)
                        }
                    }
                }

                // Shared Skills (present in multiple agents)
                let sharedNames = findSharedSkills()
                if !sharedNames.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Cross-Agent Skills")
                            .font(.title2.bold())
                        Text("Skills shared across multiple agents via symlink or copy")
                            .foregroundStyle(.secondary)
                            .font(.caption)

                        ForEach(sharedNames, id: \.self) { name in
                            let agents = scanner.skills.filter { $0.name == name }.map { $0.agent.rawValue }
                            HStack {
                                Image(systemName: "link")
                                    .foregroundStyle(.blue)
                                Text(name)
                                    .fontWeight(.medium)
                                Spacer()
                                ForEach(agents, id: \.self) { agentName in
                                    Text(agentName)
                                        .font(.caption)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(.blue.opacity(0.15))
                                        .cornerRadius(4)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .padding(24)
        }
    }

    func findSharedSkills() -> [String] {
        var nameCount: [String: Int] = [:]
        for skill in scanner.skills {
            nameCount[skill.name, default: 0] += 1
        }
        return nameCount.filter { $0.value > 1 }.map { $0.key }.sorted()
    }
}

struct AgentCard: View {
    let agent: AgentType
    @EnvironmentObject var scanner: AgentScanner

    var skillCount: Int { scanner.skills.filter { $0.agent == agent }.count }
    var mcpCount: Int { scanner.mcpServers.filter { $0.agent == agent }.count }
    var pluginCount: Int { scanner.plugins.filter { $0.agent == agent }.count }
    var cliInstalled: Bool { agent.cliPath != nil }

    var accentColor: Color {
        switch agent {
        case .claudeCode: return .orange
        case .codex: return .green
        case .traeSolo: return .blue
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: agent.icon)
                    .font(.title2)
                    .foregroundStyle(accentColor)
                Text(agent.rawValue)
                    .font(.headline)
                Spacer()
                Circle()
                    .fill(FileManager.default.fileExists(atPath: agent.configDir) ? .green : .red)
                    .frame(width: 8, height: 8)
            }

            Divider()

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: "book.closed")
                        .frame(width: 16)
                    Text("\(skillCount) skills")
                    Spacer()
                }
                HStack {
                    Image(systemName: "server.rack")
                        .frame(width: 16)
                    Text("\(mcpCount) MCP servers")
                    Spacer()
                }
                HStack {
                    Image(systemName: "puzzlepiece")
                        .frame(width: 16)
                    Text("\(pluginCount) plugins")
                    Spacer()
                }
                HStack {
                    Image(systemName: "terminal")
                        .frame(width: 16)
                    Text(cliInstalled ? "CLI installed" : "No CLI")
                        .foregroundStyle(cliInstalled ? .primary : .secondary)
                    Spacer()
                }
            }
            .font(.caption)

            HStack {
                Text(agent.configDir)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
                Spacer()
                Button(action: {
                    NSWorkspace.shared.open(URL(fileURLWithPath: agent.configDir))
                }) {
                    Image(systemName: "folder")
                }
                .buttonStyle(.borderless)
                .help("Open in Finder")
            }
        }
        .padding(16)
        .background(.background)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(accentColor.opacity(0.3), lineWidth: 1)
        )
    }
}

struct StatBox: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            Text(value)
                .font(.title.bold())
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(.background)
        .cornerRadius(10)
        .shadow(color: .black.opacity(0.05), radius: 3, y: 1)
    }
}

struct RecentSkillRow: View {
    let skill: Skill

    var accentColor: Color {
        switch skill.agent {
        case .claudeCode: return .orange
        case .codex: return .green
        case .traeSolo: return .blue
        }
    }

    var body: some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 3)
                .fill(accentColor)
                .frame(width: 4)

            VStack(alignment: .leading, spacing: 2) {
                Text(skill.name)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)
                Text(skill.agent.rawValue)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if skill.isSymlink {
                Image(systemName: "link")
                    .font(.caption2)
                    .foregroundStyle(.blue)
            }
            Text(skill.modifiedDate, style: .relative)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(8)
        .background(.background)
        .cornerRadius(6)
    }
}
