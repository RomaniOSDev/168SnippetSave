//
//  SnippetRow.swift
//  168SnippetSave
//

import SwiftUI

struct SnippetRow: View {
    let snippet: CodeSnippet

    var body: some View {
        SnippetListCell(snippet: snippet)
    }
}
