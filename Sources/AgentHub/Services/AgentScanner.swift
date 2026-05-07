import Foundation

class AgentScanner: ObservableObject {
    @Published var skills: [Skill] = []
    @Published var mcpServers: [MCPServer] = []
    @Published var plugins: [AgentPlugin] = []
    @Published var cliTools: [CLITool] = []
    @Published var isScanning = false

    private let fm = FileManager.default

    func scanAll() {
        isScanning = true
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self else { return }
            var allSkills: [Skill] = []
            var allMCPs: [MCPServer] = []
            var allPlugins: [AgentPlugin] = []
            var allCLIs: [CLITool] = []

            for agent in AgentType.allCases {
                allSkills.append(contentsOf: self.scanSkills(for: agent))
                allMCPs.append(contentsOf: self.scanMCPServers(for: agent))
                allPlugins.append(contentsOf: self.scanPlugins(for: agent))
                if let cli = self.scanCLI(for: agent) {
                    allCLIs.append(cli)
                }
            }

            DispatchQueue.main.async {
                self.skills = allSkills.sorted { $0.name < $1.name }
                self.mcpServers = allMCPs
                self.plugins = allPlugins
                self.cliTools = allCLIs
                self.isScanning = false
            }
        }
    }

    // MARK: - Skills

    func scanSkills(for agent: AgentType) -> [Skill] {
        let dir = agent.skillsDir
        guard fm.fileExists(atPath: dir) else { return [] }
        guard let items = try? fm.contentsOfDirectory(atPath: dir) else { return [] }

        return items.compactMap { item -> Skill? in
            guard !item.hasPrefix(".") else { return nil }
            let path = "\(dir)/\(item)"
            var isDir: ObjCBool = false
            guard fm.fileExists(atPath: path, isDirectory: &isDir), isDir.boolValue else { return nil }
            return Skill.parse(directory: path, agent: agent)
        }
    }

    // MARK: - MCP Servers

    func scanMCPServers(for agent: AgentType) -> [MCPServer] {
        switch agent {
        case .claudeCode:
            return scanClaudeCodeMCPs()
        case .codex:
            return scanCodexMCPs()
        case .traeSolo:
            return scanTraeSoloMCPs()
        }
    }

    private func scanClaudeCodeMCPs() -> [MCPServer] {
        let settingsPath = "\(AgentType.claudeCode.configDir)/settings.json"
        guard let data = fm.contents(atPath: settingsPath),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let mcps = json["mcpServers"] as? [String: Any] else { return [] }

        return mcps.compactMap { key, value -> MCPServer? in
            guard let config = value as? [String: Any],
                  let command = config["command"] as? String else { return nil }
            let args = config["args"] as? [String] ?? []
            return MCPServer(id: "claude:\(key)", name: key, agent: .claudeCode,
                           command: command, args: args, source: settingsPath)
        }
    }

    private func scanCodexMCPs() -> [MCPServer] {
        let configPath = "\(AgentType.codex.configDir)/config.toml"
        guard let content = try? String(contentsOfFile: configPath, encoding: .utf8) else { return [] }

        var servers: [MCPServer] = []
        var currentName = ""
        var currentCommand = ""
        var currentArgs: [String] = []
        var inMCP = false

        for line in content.components(separatedBy: "\n") {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("[mcp_servers.") {
                if inMCP && !currentName.isEmpty {
                    servers.append(MCPServer(id: "codex:\(currentName)", name: currentName,
                                           agent: .codex, command: currentCommand,
                                           args: currentArgs, source: configPath))
                }
                currentName = trimmed.replacingOccurrences(of: "[mcp_servers.", with: "")
                    .replacingOccurrences(of: "]", with: "")
                currentCommand = ""
                currentArgs = []
                inMCP = true
            } else if inMCP {
                if trimmed.hasPrefix("command = ") {
                    currentCommand = trimmed.replacingOccurrences(of: "command = ", with: "")
                        .trimmingCharacters(in: CharacterSet(charactersIn: "\""))
                } else if trimmed.hasPrefix("args = ") {
                    let argsStr = trimmed.replacingOccurrences(of: "args = ", with: "")
                    // Simple TOML array parse
                    let cleaned = argsStr.trimmingCharacters(in: CharacterSet(charactersIn: "[]"))
                    currentArgs = cleaned.components(separatedBy: ",").map {
                        $0.trimmingCharacters(in: .whitespaces)
                         .trimmingCharacters(in: CharacterSet(charactersIn: "\""))
                    }.filter { !$0.isEmpty }
                }
            }
        }
        if inMCP && !currentName.isEmpty {
            servers.append(MCPServer(id: "codex:\(currentName)", name: currentName,
                                   agent: .codex, command: currentCommand,
                                   args: currentArgs, source: configPath))
        }
        return servers
    }

    private func scanTraeSoloMCPs() -> [MCPServer] {
        let mcpDir = "\(AgentType.traeSolo.configDir)/mcps"
        guard fm.fileExists(atPath: mcpDir) else { return [] }
        guard let items = try? fm.contentsOfDirectory(atPath: mcpDir) else { return [] }

        return items.compactMap { item -> MCPServer? in
            let path = "\(mcpDir)/\(item)"
            guard item.hasSuffix(".json"),
                  let data = fm.contents(atPath: path),
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let command = json["command"] as? String else { return nil }
            let args = json["args"] as? [String] ?? []
            let name = item.replacingOccurrences(of: ".json", with: "")
            return MCPServer(id: "trae:\(name)", name: name, agent: .traeSolo,
                           command: command, args: args, source: path)
        }
    }

    // MARK: - Plugins

    func scanPlugins(for agent: AgentType) -> [AgentPlugin] {
        switch agent {
        case .claudeCode:
            return scanClaudePlugins()
        case .codex:
            return scanCodexPlugins()
        case .traeSolo:
            return scanTraeExtensions()
        }
    }

    private func scanClaudePlugins() -> [AgentPlugin] {
        let dir = "\(AgentType.claudeCode.configDir)/plugins"
        guard fm.fileExists(atPath: dir),
              let items = try? fm.contentsOfDirectory(atPath: dir) else { return [] }
        return items.filter { !$0.hasPrefix(".") }.map { item in
            AgentPlugin(id: "claude:plugin:\(item)", name: item, agent: .claudeCode,
                       enabled: true, source: "\(dir)/\(item)")
        }
    }

    private func scanCodexPlugins() -> [AgentPlugin] {
        let configPath = "\(AgentType.codex.configDir)/config.toml"
        guard let content = try? String(contentsOfFile: configPath, encoding: .utf8) else { return [] }

        var plugins: [AgentPlugin] = []
        for line in content.components(separatedBy: "\n") {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("[plugins.\"") {
                let name = trimmed.replacingOccurrences(of: "[plugins.\"", with: "")
                    .replacingOccurrences(of: "\"]", with: "")
                let enabled = content.contains("\(trimmed)\nenabled = true")
                plugins.append(AgentPlugin(id: "codex:plugin:\(name)", name: name,
                                          agent: .codex, enabled: true, source: configPath))
            }
        }
        return plugins
    }

    private func scanTraeExtensions() -> [AgentPlugin] {
        let dir = "\(AgentType.traeSolo.configDir)/extensions"
        guard fm.fileExists(atPath: dir),
              let items = try? fm.contentsOfDirectory(atPath: dir) else { return [] }
        return items.filter { !$0.hasPrefix(".") }.map { item in
            AgentPlugin(id: "trae:ext:\(item)", name: item, agent: .traeSolo,
                       enabled: true, source: "\(dir)/\(item)")
        }
    }

    // MARK: - CLI Tools

    func scanCLI(for agent: AgentType) -> CLITool? {
        guard let path = agent.cliPath else { return nil }
        let version = getCLIVersion(path: path, agent: agent)
        return CLITool(id: "cli:\(agent.rawValue)", name: agent.rawValue,
                      path: path, version: version, agent: agent)
    }

    private func getCLIVersion(path: String, agent: AgentType) -> String {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: path)
        process.arguments = ["--version"]
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        do {
            try process.run()
            process.waitUntilExit()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            return String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "unknown"
        } catch {
            return "unknown"
        }
    }

    // MARK: - Skill Operations

    func symlinkSkill(_ skill: Skill, to targetAgent: AgentType) throws {
        let targetDir = "\(targetAgent.skillsDir)/\(skill.name)"
        if fm.fileExists(atPath: targetDir) {
            throw NSError(domain: "AgentHub", code: 1,
                         userInfo: [NSLocalizedDescriptionKey: "Skill '\(skill.name)' already exists in \(targetAgent.rawValue)"])
        }
        try fm.createDirectory(atPath: targetAgent.skillsDir, withIntermediateDirectories: true)
        try fm.createSymbolicLink(atPath: targetDir, withDestinationPath: skill.path)
    }

    func deleteSkill(_ skill: Skill) throws {
        try fm.removeItem(atPath: skill.path)
    }

    func readSkillContent(_ skill: Skill) -> String {
        let candidates = ["SKILL.md", "instructions.md", "README.md", "index.md"]
        for candidate in candidates {
            let path = "\(skill.path)/\(candidate)"
            if let content = try? String(contentsOfFile: path, encoding: .utf8) {
                return content
            }
        }
        // List directory contents as fallback
        if let items = try? fm.contentsOfDirectory(atPath: skill.path) {
            return "## Files in \(skill.name)\n\n" + items.map { "- \($0)" }.joined(separator: "\n")
        }
        return "No content found."
    }
}
