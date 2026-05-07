import Foundation

class HotStore: ObservableObject {
    @Published var items: [HotStoreItem] = []
    private let storePath: String

    init() {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        let dir = "\(home)/.agenthub"
        storePath = "\(dir)/hotstore.json"
        try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
        load()
    }

    func load() {
        guard let data = FileManager.default.contents(atPath: storePath),
              let decoded = try? JSONDecoder().decode([HotStoreItem].self, from: data) else {
            items = Self.defaultItems()
            save()
            return
        }
        items = decoded
    }

    func save() {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        if let data = try? encoder.encode(items) {
            FileManager.default.createFile(atPath: storePath, contents: data)
        }
    }

    func addItem(name: String, description: String, source: String, tags: [String] = []) {
        let item = HotStoreItem(name: name, description: description, source: source, tags: tags)
        items.append(item)
        save()
    }

    func removeItem(_ item: HotStoreItem) {
        items.removeAll { $0.id == item.id }
        save()
    }

    func toggleInstalled(_ item: HotStoreItem) {
        if let idx = items.firstIndex(where: { $0.id == item.id }) {
            items[idx].installed.toggle()
            save()
        }
    }

    static func defaultItems() -> [HotStoreItem] {
        return [
            HotStoreItem(name: "baoyu-translate",
                        description: "Multi-mode translation: quick, normal, refined. Custom glossaries.",
                        source: "https://github.com/JimLiu/baoyu-skills",
                        tags: ["translation", "i18n"]),
            HotStoreItem(name: "baoyu-diagram",
                        description: "Professional dark-themed SVG diagrams — architecture, flowcharts, mind maps.",
                        source: "https://github.com/JimLiu/baoyu-skills",
                        tags: ["diagram", "visualization"]),
            HotStoreItem(name: "baoyu-image-gen",
                        description: "AI image generation with OpenAI, Google, DashScope, MiniMax, Jimeng.",
                        source: "https://github.com/JimLiu/baoyu-skills",
                        tags: ["image", "generation"]),
            HotStoreItem(name: "lark-doc",
                        description: "Feishu/Lark document read, create, and edit with Markdown.",
                        source: "built-in",
                        tags: ["lark", "document"]),
            HotStoreItem(name: "wecomcli-msg",
                        description: "WeCom messaging — chat history, send messages, media files.",
                        source: "built-in",
                        tags: ["wecom", "messaging"]),
            HotStoreItem(name: "khazix-writer",
                        description: "Public account long-form writing in Khazix style.",
                        source: "custom",
                        tags: ["writing", "content"]),
        ]
    }
}
