//
//  ProgrammingLanguage.swift
//  168SnippetSave
//

import SwiftUI

enum ProgrammingLanguage: String, CaseIterable, Codable {
    case swift = "Swift"
    case python = "Python"
    case javascript = "JavaScript"
    case typescript = "TypeScript"
    case java = "Java"
    case kotlin = "Kotlin"
    case cpp = "C++"
    case csharp = "C#"
    case go = "Go"
    case rust = "Rust"
    case php = "PHP"
    case ruby = "Ruby"
    case html = "HTML"
    case css = "CSS"
    case sql = "SQL"
    case bash = "Bash"
    case yaml = "YAML"
    case json = "JSON"
    case markdown = "Markdown"
    case other = "Other"

    /// SF Symbols available on iOS 16+ (no brand-specific symbols like `python` / `swift`).
    var icon: String {
        switch self {
        case .swift: return "bird.fill"
        case .python: return "leaf.fill"
        case .javascript: return "j.square.fill"
        case .typescript: return "t.square.fill"
        case .java: return "cup.and.saucer.fill"
        case .kotlin: return "k.square.fill"
        case .cpp: return "c.square.fill"
        case .csharp: return "number.square.fill"
        case .go: return "g.circle.fill"
        case .rust: return "hammer.fill"
        case .php: return "p.square.fill"
        case .ruby: return "r.square.fill"
        case .html: return "chevron.left.forwardslash.chevron.right"
        case .css: return "paintbrush.fill"
        case .sql: return "cylinder.fill"
        case .bash: return "terminal.fill"
        case .yaml: return "doc.text.fill"
        case .json: return "curlybraces.square.fill"
        case .markdown: return "textformat"
        case .other: return "doc.fill"
        }
    }

    var color: Color {
        switch self {
        case .swift, .python, .javascript, .typescript, .kotlin, .go, .rust, .bash:
            return .snippetKeyword
        default:
            return .snippetKeyword.opacity(0.8)
        }
    }
}
