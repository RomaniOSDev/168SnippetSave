//
//  SnippetVersion.swift
//  168SnippetSave
//

import Foundation

struct SnippetVersion: Identifiable, Codable, Hashable {
    let id: UUID
    let savedAt: Date
    var title: String
    var code: String
    var language: ProgrammingLanguage
    var tags: [String]
    var snippetDescription: String
}
