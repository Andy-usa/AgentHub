import SwiftUI

struct HotStoreView: View {
    @EnvironmentObject var hotStore: HotStore
    @State private var showAddSheet = false
    @State private var searchText = ""

    var filteredItems: [HotStoreItem] {
        if searchText.isEmpty { return hotStore.items }
        let query = searchText.lowercased()
        return hotStore.items.filter {
            $0.name.lowercased().contains(query) ||
            $0.description.lowercased().contains(query) ||
            $0.tags.contains(where: { $0.lowercased().contains(query) })
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Hot Store")
                        .font(.largeTitle.bold())
                    Text("Curate and collect your favorite skills for later use")
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button(action: { showAddSheet = true }) {
                    Label("Add Skill", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(24)

            // Search
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Search store...", text: $searchText)
                    .textFieldStyle(.plain)
            }
            .padding(8)
            .background(.bar)
            .cornerRadius(8)
            .padding(.horizontal, 24)

            Divider()
                .padding(.top, 12)

            // Items Grid
            ScrollView {
                if filteredItems.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "star.square.on.square")
                            .font(.system(size: 48))
                            .foregroundStyle(.secondary)
                        Text("No items yet")
                            .foregroundStyle(.secondary)
                        Button("Add your first skill") { showAddSheet = true }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(60)
                } else {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(filteredItems) { item in
                            HotStoreCard(item: item)
                        }
                    }
                    .padding(24)
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            AddHotStoreItemSheet(isPresented: $showAddSheet)
        }
    }
}

struct HotStoreCard: View {
    let item: HotStoreItem
    @EnvironmentObject var hotStore: HotStore
    @EnvironmentObject var scanner: AgentScanner
    @State private var showInstallPicker = false
    @State private var installTarget: AgentType = .claudeCode

    var isInstalledAnywhere: Bool {
        scanner.skills.contains { $0.name == item.name }
    }

    var installedAgents: [AgentType] {
        let names = Set(scanner.skills.filter { $0.name == item.name }.map { $0.agent })
        return AgentType.allCases.filter { names.contains($0) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(item.name)
                    .font(.headline)
                    .lineLimit(1)
                Spacer()
                if isInstalledAnywhere {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                        .help("Installed")
                }
                Menu {
                    Button("Remove from store", role: .destructive) {
                        hotStore.removeItem(item)
                    }
                } label: {
                    Image(systemName: "ellipsis")
                }
                .buttonStyle(.borderless)
            }

            Text(item.description)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(3)

            HStack(spacing: 4) {
                ForEach(item.tags, id: \.self) { tag in
                    Text(tag)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.blue.opacity(0.1))
                        .cornerRadius(4)
                }
            }

            Divider()

            HStack {
                if !installedAgents.isEmpty {
                    ForEach(installedAgents) { agent in
                        Text(agent.rawValue)
                            .font(.caption2)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(.green.opacity(0.1))
                            .cornerRadius(3)
                    }
                }

                Spacer()

                Text(item.source)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }

            Text("Added \(item.addedDate, style: .relative) ago")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .background(.background)
        .cornerRadius(10)
        .shadow(color: .black.opacity(0.06), radius: 3, y: 1)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.gray.opacity(0.15), lineWidth: 1)
        )
    }
}

struct AddHotStoreItemSheet: View {
    @Binding var isPresented: Bool
    @EnvironmentObject var hotStore: HotStore
    @State private var name = ""
    @State private var description = ""
    @State private var source = ""
    @State private var tagsText = ""

    var body: some View {
        VStack(spacing: 16) {
            Text("Add to Hot Store")
                .font(.headline)

            Form {
                TextField("Skill Name", text: $name)
                TextField("Description", text: $description)
                TextField("Source (URL or path)", text: $source)
                TextField("Tags (comma separated)", text: $tagsText)
            }
            .formStyle(.grouped)

            HStack {
                Button("Cancel") { isPresented = false }
                    .keyboardShortcut(.cancelAction)
                Spacer()
                Button("Add") {
                    let tags = tagsText.components(separatedBy: ",")
                        .map { $0.trimmingCharacters(in: .whitespaces) }
                        .filter { !$0.isEmpty }
                    hotStore.addItem(name: name, description: description, source: source, tags: tags)
                    isPresented = false
                }
                .keyboardShortcut(.defaultAction)
                .disabled(name.isEmpty)
            }
        }
        .padding(24)
        .frame(width: 460)
    }
}
