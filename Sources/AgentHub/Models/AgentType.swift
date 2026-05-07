import Foundation

enum AgentType: String, CaseIterable, Identifiable, Codable {
    case claudeCode = "Claude Code"
    case codex = "Codex"
    case traeSolo = "Trae Solo"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .claudeCode: return "terminal"
        case .codex: return "cpu"
        case .traeSolo: return "hammer"
        }
    }

    var accentColorName: String {
        switch self {
        case .claudeCode: return "orange"
        case .codex: return "green"
        case .traeSolo: return "blue"
        }
    }

    var configDir: String {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        switch self {
        case .claudeCode: return "\(home)/.claude"
        case .codex: return "\(home)/.codex"
        case .traeSolo: return "\(home)/.trae"
        }
    }

    var skillsDir: String {
        return "\(configDir)/skills"
    }

    var cliPath: String? {
        let paths = ["/opt/homebrew/bin", "/usr/local/bin"]
        let name: String
        switch self {
        case .claudeCode: name = "claude"
        case .codex: name = "codex"
        case .traeSolo: return nil
        }
        for base in paths {
            let full = "\(base)/\(name)"
            if FileManager.default.fileExists(atPath: full) {
                return full
            }
        }
        return nil
    }
}
