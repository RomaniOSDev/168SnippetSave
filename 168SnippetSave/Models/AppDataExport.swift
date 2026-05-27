//
//  AppDataExport.swift
//  168SnippetSave
//

import Foundation

struct AppDataExport: Codable {
    var snippets: [CodeSnippet]
    var collections: [SnippetCollection]
    var tagMetadata: [String: TagMetadata]
    var exportedAt: Date
}
