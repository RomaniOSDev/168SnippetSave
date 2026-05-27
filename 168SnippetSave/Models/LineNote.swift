//
//  LineNote.swift
//  168SnippetSave
//

import Foundation

struct LineNote: Identifiable, Codable, Hashable {
    var id: Int { lineNumber }
    let lineNumber: Int
    var note: String
}
