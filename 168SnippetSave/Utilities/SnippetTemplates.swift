//
//  SnippetTemplates.swift
//  168SnippetSave
//

import Foundation

struct SnippetTemplate: Identifiable {
    var id: String { name }
    let name: String
    let language: ProgrammingLanguage
    let code: String
    let suggestedTags: [String]
}

enum SnippetTemplates {
    static let all: [SnippetTemplate] = [
        SnippetTemplate(
            name: "Swift Function",
            language: .swift,
            code: """
            func example() {
                // Your code here
            }
            """,
            suggestedTags: ["swift", "function"]
        ),
        SnippetTemplate(
            name: "Swift Struct",
            language: .swift,
            code: """
            struct Example {
                let id: UUID
                var name: String
            }
            """,
            suggestedTags: ["swift", "struct"]
        ),
        SnippetTemplate(
            name: "Python Function",
            language: .python,
            code: """
            def example():
                pass
            """,
            suggestedTags: ["python", "function"]
        ),
        SnippetTemplate(
            name: "JavaScript Arrow",
            language: .javascript,
            code: """
            const example = () => {
              // Your code here
            };
            """,
            suggestedTags: ["javascript", "function"]
        ),
        SnippetTemplate(
            name: "SQL Query",
            language: .sql,
            code: """
            SELECT *
            FROM table_name
            WHERE condition = true;
            """,
            suggestedTags: ["sql", "query"]
        ),
        SnippetTemplate(
            name: "HTML Boilerplate",
            language: .html,
            code: """
            <!DOCTYPE html>
            <html lang="en">
            <head>
              <meta charset="UTF-8">
              <title>Page</title>
            </head>
            <body>
            </body>
            </html>
            """,
            suggestedTags: ["html", "boilerplate"]
        ),
        SnippetTemplate(
            name: "Bash Script",
            language: .bash,
            code: """
            #!/bin/bash
            echo "Hello"
            """,
            suggestedTags: ["bash", "script"]
        ),
        SnippetTemplate(
            name: "JSON Object",
            language: .json,
            code: """
            {
              "key": "value"
            }
            """,
            suggestedTags: ["json"]
        )
    ]

    static func forLanguage(_ language: ProgrammingLanguage) -> [SnippetTemplate] {
        all.filter { $0.language == language }
    }
}
