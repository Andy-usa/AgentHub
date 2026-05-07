import Foundation

struct MCPServer: Identifiable, Hashable {
    let id: String
    let name: String
    let agent: AgentType
    let command: String
    let args: [String]
    let source: String // config file path

    var displayCommand: String {
        ([command] + args).joined(separator: " ")
    }
}

struct AgentPlugin: Identifiable, Hashable {
    let id: String
    let name: String
    let agent: AgentType
    let enabled: Bool
    let source: String
}

struct CLITool: Identifiable, Hashable {
    let id: String
    let name: String
    let path: String
    let version: String
    let agent: AgentType?
}

struct HotStoreItem: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var description: String
    var source: String // URL or local path
    var tags: [String]
    var addedDate: Date
    var installed: Bool

    init(name: String, description: String, source: String, tags: [String] = []) {
        self.id = UUID().uuidString
        self.name = name
        self.description = description
        self.source = source
        self.tags = tags
        self.addedDate = Date()
        self.installed = false
    }
}
