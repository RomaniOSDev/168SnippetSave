//
//  SnippetCollection.swift
//  168SnippetSave
//

import SwiftUI

struct SnippetCollection: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var icon: String
    var colorHex: String

    var color: Color {
        Color(hex: colorHex) ?? .snippetKeyword
    }
}
