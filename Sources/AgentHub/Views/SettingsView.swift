import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var scanner: AgentScanner

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Settings & Configs")
                    .font(.largeTitle.bold())

                // Agent Config Files
                ForEach(AgentType.allCases) { agent in
                    AgentConfigSection(agent: agent)
                }

                // About
                VStack(alignment: .leading, spacing: 8) {
                    Text("About AgentHub")
                        .font(.title2.bold())

                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Version 1.0.0")
                                .font(.subheadline)
                            Text("A native macOS app for managing AI coding agent resources")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("Data stored at:")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("~/.agenthub/")
                                .font(.caption.monospaced())
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(16)
                    .background(.background)
                    .cornerRadius(10)
                    .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
                }

                // Paths Reference
                VStack(alignment: .leading, spacing: 8) {
                    Text("Resource Paths Reference")
                        .font(.title2.bold())

                    ForEach(AgentType.allCases) { agent in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(agent.rawValue)
                                .font(.headline)
                            pathRow("Config", agent.configDir)
                            pathRow("Skills", agent.skillsDir)
                            if let cli = agent.cliPath {
                                pathRow("CLI", cli)
                            }
                        }
                        .padding(12)
                        .background(.background)
                        .cornerRadius(8)
                    }
                }
            }
            .padding(24)
        }
    }

    func pathRow(_ label: String, _ path: String) -> some View {
        HStack {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 50, alignment: .leading)
            Text(path)
                .font(.caption.monospaced())
                .textSelection(.enabled)
            Spacer()
            Button(action: {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(path, forType: .string)
            }) {
                Image(systemName: "doc.on.doc")
            }
            .buttonStyle(.borderless)
            .help("Copy path")
        }
    }
}

struct AgentConfigSection: View {
    let agent: AgentType
    @State private var configContent = ""
    @State private var isEditing = false
    @State private var editedContent = ""

    var configPath: String {
        switch agent {
        case .claudeCode: return "\(agent.configDir)/settings.json"
        case .codex: return "\(agent.configDir)/config.toml"
        case .traeSolo: return "\(agent.configDir)/argv.json"
        }
    }

    var configExists: Bool {
        FileManager.default.fileExists(atPath: configPath)
    }

    var accentColor: Color {
        switch agent {
        case .claudeCode: return .orange
        case .codex: return .green
        case .traeSolo: return .blue
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: agent.icon)
                    .foregroundStyle(accentColor)
                Text("\(agent.rawValue) Config")
                    .font(.title2.bold())
                Spacer()

                if configExists {
                    Button(action: {
                        NSWorkspace.shared.open(URL(fileURLWithPath: configPath))
                    }) {
                        Label("Open File", systemImage: "doc.text")
                    }
                    .buttonStyle(.borderless)

                    Button(action: {
                        if isEditing {
                            // Save
                            try? editedContent.write(toFile: configPath, atomically: true, encoding: .utf8)
                            configContent = editedContent
                            isEditing = false
                        } else {
                            editedContent = configContent
                            isEditing = true
                        }
                    }) {
                        Label(isEditing ? "Save" : "Edit", systemImage: isEditing ? "checkmark" : "pencil")
                    }
                    .buttonStyle(.borderless)

                    if isEditing {
                        Button("Cancel") {
                            isEditing = false
                        }
                        .buttonStyle(.borderless)
                    }
                }
            }

            if configExists {
                if isEditing {
                    TextEditor(text: $editedContent)
                        .font(.system(.caption, design: .monospaced))
                        .frame(minHeight: 200)
                        .border(Color.gray.opacity(0.3), width: 1)
                } else {
                    Text(configContent)
                        .font(.system(.caption, design: .monospaced))
                        .textSelection(.enabled)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.black.opacity(0.03))
                        .cornerRadius(8)
                }

                Text(configPath)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            } else {
                Text("Config file not found at \(configPath)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .background(.background)
        .cornerRadius(10)
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
        .onAppear { loadConfig() }
    }

    func loadConfig() {
        if let content = try? String(contentsOfFile: configPath, encoding: .utf8) {
            configContent = content
        }
    }
}
