//
//  CodeBlockView.swift
//  168SnippetSave
//

import SwiftUI

struct CodeBlockView: View {
    let code: String
    let language: ProgrammingLanguage
    var lineNotes: [LineNote] = []
    var showLineNumbers: Bool = true
    var highlightSyntax: Bool = true

    private var lines: [String] {
        code.components(separatedBy: .newlines)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                let lineNumber = index + 1
                HStack(alignment: .top, spacing: 8) {
                    if showLineNumbers {
                        Text("\(lineNumber)")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(.gray)
                            .frame(width: 28, alignment: .trailing)
                    }

                    if highlightSyntax {
                        highlightedLine(line, language: language)
                            .font(.system(.body, design: .monospaced))
                    } else {
                        Text(line.isEmpty ? " " : line)
                            .font(.system(.body, design: .monospaced))
                            .foregroundColor(.snippetString)
                    }

                    Spacer(minLength: 0)
                }
                .padding(.vertical, 2)

                if let note = lineNotes.first(where: { $0.lineNumber == lineNumber }) {
                    Text("↳ \(note.note)")
                        .font(.caption)
                        .foregroundColor(.snippetKeyword.opacity(0.9))
                        .padding(.leading, showLineNumbers ? 36 : 0)
                }
            }
        }
        .padding()
    }

    @ViewBuilder
    private func highlightedLine(_ line: String, language: ProgrammingLanguage) -> some View {
        let tokens = SyntaxHighlighter.tokenize(line: line, language: language)
        HStack(spacing: 0) {
            ForEach(Array(tokens.enumerated()), id: \.offset) { _, token in
                Text(token.text)
                    .foregroundColor(SyntaxHighlighter.color(for: token.kind))
            }
        }
    }
}
