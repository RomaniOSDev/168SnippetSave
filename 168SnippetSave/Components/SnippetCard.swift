//
//  SnippetCard.swift
//  168SnippetSave
//

import SwiftUI

struct SnippetCard: View {
    let snippet: CodeSnippet
    var collection: SnippetCollection?

    var body: some View {
        SnippetGridCell(snippet: snippet, collection: collection)
    }
}
