//
//  TagSnippetRow.swift
//  168SnippetSave
//

import SwiftUI

struct TagSnippetRow: View {
    let snippet: CodeSnippet

    var body: some View {
        SnippetListCell(snippet: snippet, style: .tagged)
            .padding(.horizontal, 20)
    }
}
