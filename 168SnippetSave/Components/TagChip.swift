//
//  TagChip.swift
//  168SnippetSave
//

import SwiftUI

struct TagChip: View {
    let tag: String
    let count: Int
    let isSelected: Bool
    var color: Color = .snippetKeyword
    var category: String?

    var body: some View {
        TagGridCell(
            tag: tag,
            count: count,
            isSelected: isSelected,
            color: color,
            category: category ?? TagCategory.other.rawValue
        )
    }
}
