//
//  SyntaxHighlighter.swift
//  168SnippetSave
//

import SwiftUI

enum SyntaxTokenKind {
    case keyword
    case string
    case comment
    case number
    case plain
}

struct SyntaxToken {
    let text: String
    let kind: SyntaxTokenKind
}

enum SyntaxHighlighter {
    private static let keywords: [ProgrammingLanguage: Set<String>] = [
        .swift: ["func", "let", "var", "class", "struct", "enum", "import", "return", "if", "else", "guard", "switch", "case", "for", "while", "true", "false", "nil", "self", "init", "final", "private", "public", "static"],
        .python: ["def", "class", "import", "from", "return", "if", "elif", "else", "for", "while", "True", "False", "None", "with", "as", "pass", "lambda", "in"],
        .javascript: ["function", "const", "let", "var", "return", "if", "else", "for", "while", "class", "import", "export", "from", "true", "false", "null", "undefined", "async", "await", "new"],
        .typescript: ["function", "const", "let", "var", "return", "if", "else", "interface", "type", "class", "import", "export", "true", "false", "null", "async", "await"],
        .java: ["class", "public", "private", "static", "void", "int", "return", "if", "else", "for", "while", "new", "import", "package", "true", "false", "null"],
        .kotlin: ["fun", "val", "var", "class", "return", "if", "else", "for", "while", "true", "false", "null", "import", "package"],
        .go: ["func", "var", "const", "return", "if", "else", "for", "range", "package", "import", "struct", "interface", "true", "false", "nil"],
        .rust: ["fn", "let", "mut", "struct", "enum", "impl", "return", "if", "else", "for", "while", "match", "use", "pub", "true", "false", "None", "Some"],
        .sql: ["SELECT", "FROM", "WHERE", "INSERT", "UPDATE", "DELETE", "JOIN", "ON", "AND", "OR", "ORDER", "BY", "GROUP", "HAVING", "LIMIT", "CREATE", "TABLE"],
        .bash: ["if", "then", "else", "fi", "for", "do", "done", "echo", "export", "function"],
        .php: ["function", "class", "public", "private", "return", "if", "else", "foreach", "true", "false", "null", "echo"],
        .ruby: ["def", "class", "end", "if", "else", "return", "true", "false", "nil", "module"],
        .csharp: ["class", "public", "private", "static", "void", "return", "if", "else", "for", "while", "true", "false", "null", "using", "namespace"],
        .cpp: ["class", "public", "private", "return", "if", "else", "for", "while", "true", "false", "nullptr", "include", "namespace"],
        .html: ["html", "head", "body", "div", "span", "script", "style", "meta", "link", "title"],
        .css: ["color", "background", "margin", "padding", "display", "flex", "grid", "font", "border"],
        .json: ["true", "false", "null"],
        .yaml: ["true", "false", "null"],
        .markdown: [],
        .other: []
    ]

    static func color(for kind: SyntaxTokenKind) -> Color {
        switch kind {
        case .keyword: return .snippetKeyword
        case .string, .comment: return .snippetString
        case .number: return .snippetString.opacity(0.85)
        case .plain: return .white.opacity(0.9)
        }
    }

    static func tokenize(line: String, language: ProgrammingLanguage) -> [SyntaxToken] {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        if trimmed.hasPrefix("//") || trimmed.hasPrefix("#") && language != .csharp {
            return [SyntaxToken(text: line, kind: .comment)]
        }
        if trimmed.hasPrefix("/*") || trimmed.hasPrefix("*") {
            return [SyntaxToken(text: line, kind: .comment)]
        }

        var tokens: [SyntaxToken] = []
        var current = ""
        var inString = false
        var stringChar: Character?

        func flushPlain() {
            guard !current.isEmpty else { return }
            let words = splitPreservingSpaces(current)
            for word in words {
                let clean = word.trimmingCharacters(in: .punctuationCharacters.union(.symbols))
                let langKeywords = keywords[language] ?? []
                let isKeyword = langKeywords.contains(clean) || langKeywords.contains(word)
                let isNumber = Double(clean) != nil || Int(clean) != nil
                if isKeyword {
                    tokens.append(SyntaxToken(text: word, kind: .keyword))
                } else if isNumber {
                    tokens.append(SyntaxToken(text: word, kind: .number))
                } else {
                    tokens.append(SyntaxToken(text: word, kind: .plain))
                }
            }
            current = ""
        }

        for char in line {
            if inString {
                current.append(char)
                if char == stringChar {
                    tokens.append(SyntaxToken(text: current, kind: .string))
                    current = ""
                    inString = false
                    stringChar = nil
                }
                continue
            }
            if char == "\"" || char == "'" {
                flushPlain()
                inString = true
                stringChar = char
                current.append(char)
                continue
            }
            if char.isLetter || char.isNumber || char == "_" || char == "#" {
                current.append(char)
            } else {
                flushPlain()
                tokens.append(SyntaxToken(text: String(char), kind: .plain))
            }
        }
        flushPlain()
        if inString, !current.isEmpty {
            tokens.append(SyntaxToken(text: current, kind: .string))
        }
        return tokens.isEmpty ? [SyntaxToken(text: line, kind: .plain)] : tokens
    }

    private static func splitPreservingSpaces(_ text: String) -> [String] {
        var result: [String] = []
        var buffer = ""
        for char in text {
            if char.isWhitespace {
                if !buffer.isEmpty {
                    result.append(buffer)
                    buffer = ""
                }
                result.append(String(char))
            } else {
                buffer.append(char)
            }
        }
        if !buffer.isEmpty { result.append(buffer) }
        return result
    }
}
