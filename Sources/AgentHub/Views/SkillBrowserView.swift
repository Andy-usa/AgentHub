import SwiftUI

struct SkillBrowserView: View {
    @EnvironmentObject var scanner: AgentScanner
    @Binding var searchText: String
    @State private var selectedAgent: AgentType? = nil
    @State private var selectedSkill: Skill? = nil
    @State private var showSyncSheet = false
    @State private var syncTarget: AgentType = .claudeCode
    @State private var showDeleteAlert = false

    var filteredSkills: [Skill] {
        var result = scanner.skills
        if let agent = selectedAgent {
            result = result.filter { $0.agent == agent }
        }
        if !searchText.isEmpty {
            let query = searchText.lowercased()
            result = result.filter {
                $0.name.lowercased().contains(query) ||
                $0.description.lowercased().contains(query)
            }
        }
        return result
    }

    var body: some View {
        HSplitView {
            // Skill List
            VStack(spacing: 0) {
                // Filter bar
                HStack(spacing: 8) {
                    filterButton(nil, label: "All (\(scanner.skills.count))")
                    ForEach(AgentType.allCases) { agent in
                        let count = scanner.skills.filter { $0.agent == agent }.count
                        filterButton(agent, label: "\(agent.rawValue) (\(count))")
                    }
                    Spacer()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(.bar)

                Divider()

                List(filteredSkills, selection: $selectedSkill) { skill in
                    SkillRow(skill: skill)
                        .tag(skill)
                }
                .listStyle(.inset)
            }
            .frame(minWidth: 340)

            // Detail Panel
            if let skill = selectedSkill {
                SkillDetailView(skill: skill, showSyncSheet: $showSyncSheet, showDeleteAlert: $showDeleteAlert)
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "book.closed")
                        .font(.system(size: 48))
                        .foregroundStyle(.secondary)
                    Text("Select a skill to view details")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .sheet(isPresented: $showSyncSheet) {
            SyncSkillSheet(skill: selectedSkill, isPresented: $showSyncSheet)
        }
        .alert("Delete Skill", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                if let skill = selectedSkill {
                    try? scanner.deleteSkill(skill)
                    selectedSkill = nil
                    scanner.scanAll()
                }
            }
        } message: {
            Text("Are you sure you want to delete '\(selectedSkill?.name ?? "")'? This cannot be undone.")
        }
    }

    func filterButton(_ agent: AgentType?, label: String) -> some View {
        Button(label) {
            selectedAgent = agent
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(selectedAgent == agent ? Color.accentColor.opacity(0.15) : Color.clear)
        .cornerRadius(6)
        .foregroundStyle(selectedAgent == agent ? .primary : .secondary)
        .font(.caption)
    }
}

struct SkillRow: View {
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
                .frame(width: 4, height: 36)

            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(skill.name)
                        .font(.subheadline.weight(.medium))
                    if skill.isSymlink {
                        Image(systemName: "link")
                            .font(.caption2)
                            .foregroundStyle(.blue)
                    }
                    if !skill.version.isEmpty {
                        Text("v\(skill.version)")
                            .font(.caption2)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 1)
                            .background(.blue.opacity(0.1))
                            .cornerRadius(3)
                    }
                }
                if !skill.description.isEmpty {
                    Text(skill.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            Text(skill.agent.rawValue)
                .font(.caption2)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(accentColor.opacity(0.12))
                .cornerRadius(4)
        }
        .padding(.vertical, 2)
    }
}

struct SkillDetailView: View {
    let skill: Skill
    @Binding var showSyncSheet: Bool
    @Binding var showDeleteAlert: Bool
    @EnvironmentObject var scanner: AgentScanner
    @State private var content = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(skill.displayName)
                        .font(.title2.bold())
                    Spacer()

                    Button(action: { showSyncSheet = true }) {
                        Label("Sync to...", systemImage: "arrow.triangle.2.circlepath")
                    }
                    .help("Symlink this skill to another agent")

                    Button(action: {
                        NSWorkspace.shared.open(URL(fileURLWithPath: skill.path))
                    }) {
                        Label("Reveal", systemImage: "folder")
                    }

                    Button(role: .destructive, action: { showDeleteAlert = true }) {
                        Label("Delete", systemImage: "trash")
                    }
                }

                HStack(spacing: 16) {
                    Label(skill.agent.rawValue, systemImage: skill.agent.icon)
                    if !skill.version.isEmpty {
                        Label("v\(skill.version)", systemImage: "tag")
                    }
                    if skill.isSymlink {
                        Label("Symlink", systemImage: "link")
                            .foregroundStyle(.blue)
                    }
                    Label(skill.path, systemImage: "folder")
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                if !skill.description.isEmpty {
                    Text(skill.description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(16)
            .background(.bar)

            Divider()

            // Content
            ScrollView {
                Text(content)
                    .font(.system(.body, design: .monospaced))
                    .textSelection(.enabled)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(minWidth: 400)
        .onAppear { content = scanner.readSkillContent(skill) }
        .onChange(of: skill) { _, newSkill in
            content = scanner.readSkillContent(newSkill)
        }
    }
}

struct SyncSkillSheet: View {
    let skill: Skill?
    @Binding var isPresented: Bool
    @EnvironmentObject var scanner: AgentScanner
    @State private var targetAgent: AgentType = .claudeCode
    @State private var resultMessage = ""
    @State private var showResult = false

    var availableTargets: [AgentType] {
        AgentType.allCases.filter { $0 != skill?.agent }
    }

    var body: some View {
        VStack(spacing: 16) {
            Text("Sync Skill to Another Agent")
                .font(.headline)

            if let skill {
                Text("Symlink '\(skill.name)' from \(skill.agent.rawValue) to:")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Picker("Target Agent", selection: $targetAgent) {
                    ForEach(availableTargets) { agent in
                        Text(agent.rawValue).tag(agent)
                    }
                }
                .pickerStyle(.segmented)
            }

            if showResult {
                Text(resultMessage)
                    .font(.caption)
                    .foregroundStyle(resultMessage.contains("Error") ? .red : .green)
                    .padding(8)
                    .background(resultMessage.contains("Error") ? Color.red.opacity(0.1) : Color.green.opacity(0.1))
                    .cornerRadius(6)
            }

            HStack {
                Button("Cancel") { isPresented = false }
                    .keyboardShortcut(.cancelAction)
                Spacer()
                Button("Sync") {
                    guard let skill else { return }
                    do {
                        try scanner.symlinkSkill(skill, to: targetAgent)
                        resultMessage = "Successfully synced to \(targetAgent.rawValue)!"
                        scanner.scanAll()
                    } catch {
                        resultMessage = "Error: \(error.localizedDescription)"
                    }
                    showResult = true
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(width: 420)
        .onAppear {
            if let first = availableTargets.first {
                targetAgent = first
            }
        }
    }
}
