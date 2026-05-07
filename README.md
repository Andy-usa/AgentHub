# AgentHub

A native macOS app to manage all your AI coding agent resources in one place.

Built with **SwiftUI** — no Electron, no WebView, no Tauri. Pure Mac-native, under 500KB.

## Why AgentHub?

If you use multiple AI coding agents (Claude Code, Codex, Trae Solo...), your skills, MCP servers, plugins, and configs are scattered across `~/.claude/`, `~/.codex/`, `~/.trae/` and more. AgentHub brings everything into a single, unified dashboard.

| Feature | Tauri-based tools | AgentHub |
|---|---|---|
| Tech stack | React + Rust + WebView | **Pure SwiftUI** |
| App size | 50-100MB | **< 500KB** |
| Launch speed | 2-3s | **< 0.5s** |
| macOS integration | Limited | **Menubar + Finder + native UI** |
| Scope | Skills only | **Skills + MCP + Plugins + CLI + Config** |

## Features

### Dashboard
Overview of all agents at a glance — skill counts, MCP servers, plugins, CLI status, recently modified skills, and cross-agent shared skills.

### Skills Browser
- Browse all skills across all agents with unified search
- Filter by agent (Claude Code / Codex / Trae Solo)
- Markdown content preview with YAML frontmatter parsing
- **Cross-agent sync** — symlink any skill to another agent in one click
- Version and symlink status indicators

### CLI & Tools Manager
- **CLI Tools** — detect installed CLIs (`claude`, `codex`) with version info
- **MCP Servers** — view all configured MCP servers across agents (Feishu, WeChat, etc.)
- **Plugins & Extensions** — manage plugins for each agent

### Hot Store
- Manually curate a collection of your favorite skills
- Tag-based organization
- Track which skills are installed and where
- Add skills from URLs, repos, or local paths for later retrieval

### Settings & Config Center
- View and edit agent config files in-app (settings.json, config.toml, argv.json)
- One-click open in Finder or external editor
- Resource paths reference for all agents

### Menubar
- Always-on menubar icon showing agent status
- Quick skill count overview
- One-click to open main window or refresh

## Supported Agents

| Agent | Config Path | Skills | CLI | MCP | Plugins |
|---|---|---|---|---|---|
| Claude Code | `~/.claude/` | `~/.claude/skills/` | `claude` | settings.json | `~/.claude/plugins/` |
| Codex | `~/.codex/` | `~/.codex/skills/` | `codex` | config.toml | config.toml `[plugins]` |
| Trae Solo | `~/.trae/` | `~/.trae/skills/` | — | `~/.trae/mcps/` | `~/.trae/extensions/` |

## Install

### Download DMG (Apple Silicon)

Download the latest DMG from [Releases](../../releases), open it, and drag **AgentHub.app** to Applications.

### Build from Source

Requires macOS 14+ and Swift 6.0+ (Xcode Command Line Tools).

```bash
git clone https://github.com/Andy-usa/AgentHub.git
cd AgentHub
swift build -c release

# Create .app bundle
mkdir -p AgentHub.app/Contents/MacOS
cp .build/release/AgentHub AgentHub.app/Contents/MacOS/
cp Info.plist AgentHub.app/Contents/

open AgentHub.app
```

## Project Structure

```
Sources/AgentHub/
├── AgentHubApp.swift           # @main App entry + Menubar
├── Models/
│   ├── AgentType.swift         # Agent definitions (paths, CLI, icons)
│   ├── Skill.swift             # Skill model + YAML frontmatter parser
│   └── MCPServer.swift         # MCP, Plugin, CLI, HotStore models
├── Services/
│   ├── AgentScanner.swift      # Scans all agent resources from filesystem
│   └── HotStore.swift          # Persistent Hot Store (JSON at ~/.agenthub/)
└── Views/
    ├── ContentView.swift       # NavigationSplitView + Sidebar
    ├── DashboardView.swift     # Agent cards, stats, recent skills
    ├── SkillBrowserView.swift  # Skill list, detail, cross-agent sync
    ├── ToolManagerView.swift   # CLI, MCP, Plugin management
    ├── HotStoreView.swift      # Curated skill marketplace
    └── SettingsView.swift      # Config editor + paths reference
```

## Data & Privacy

- **100% local** — all data stays on your machine
- **Zero telemetry** — no analytics, no tracking, no network requests
- Hot Store data persisted at `~/.agenthub/hotstore.json`
- No cloud sync — your agent configs are never uploaded

## Requirements

- macOS 14.0+ (Sonoma or later)
- Apple Silicon (arm64)

## License

MIT
