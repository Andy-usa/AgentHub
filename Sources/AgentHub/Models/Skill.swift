import Foundation

struct Skill: Identifiable, Hashable {
    let id: String
    let name: String
    let agent: AgentType
    let path: String
    let description: String
    let version: String
    let isSymlink: Bool
    let fileSize: Int64
    let modifiedDate: Date

    var displayName: String {
        name.replacingOccurrences(of: "-", with: " ").capitalized
    }

    static func parse(directory: String, agent: AgentType) -> Skill? {
        let fm = FileManager.default
        let name = (directory as NSString).lastPathComponent
        let skillMd = "\(directory)/SKILL.md"
        let instructionsMd = "\(directory)/instructions.md"
        let readmeMd = "\(directory)/README.md"

        var description = ""
        var version = ""

        // Try to read skill metadata from SKILL.md or instructions.md
        let mdPath: String
        if fm.fileExists(atPath: skillMd) {
            mdPath = skillMd
        } else if fm.fileExists(atPath: instructionsMd) {
            mdPath = instructionsMd
        } else if fm.fileExists(atPath: readmeMd) {
            mdPath = readmeMd
        } else {
            mdPath = ""
        }

        if !mdPath.isEmpty, let content = try? String(contentsOfFile: mdPath, encoding: .utf8) {
            // Parse YAML frontmatter
            if content.hasPrefix("---") {
                let parts = content.components(separatedBy: "---")
                if parts.count >= 3 {
                    let frontmatter = parts[1]
                    for line in frontmatter.components(separatedBy: "\n") {
                        let trimmed = line.trimmingCharacters(in: .whitespaces)
                        if trimmed.hasPrefix("description:") {
                            description = String(trimmed.dropFirst("description:".count)).trimmingCharacters(in: .whitespaces)
                        } else if trimmed.hasPrefix("version:") {
                            version = String(trimmed.dropFirst("version:".count)).trimmingCharacters(in: .whitespaces)
                        }
                    }
                }
            }
            // Fallback: use first heading or first line as description
            if description.isEmpty {
                for line in content.components(separatedBy: "\n") {
                    let t = line.trimmingCharacters(in: .whitespaces)
                    if t.hasPrefix("# ") {
                        description = String(t.dropFirst(2))
                        break
                    } else if !t.isEmpty && !t.hasPrefix("---") {
                        description = String(t.prefix(120))
                        break
                    }
                }
            }
        }

        // Check if symlink
        var isSymlink = false
        if let attrs = try? fm.attributesOfItem(atPath: directory) {
            isSymlink = attrs[.type] as? FileAttributeType == .typeSymbolicLink
        }

        // Get file size and mod date
        var fileSize: Int64 = 0
        var modDate = Date()
        if let attrs = try? fm.attributesOfItem(atPath: directory) {
            fileSize = attrs[.size] as? Int64 ?? 0
            modDate = attrs[.modificationDate] as? Date ?? Date()
        }

        return Skill(
            id: "\(agent.rawValue):\(name)",
            name: name,
            agent: agent,
            path: directory,
            description: description,
            version: version,
            isSymlink: isSymlink,
            fileSize: fileSize,
            modifiedDate: modDate
        )
    }
}
