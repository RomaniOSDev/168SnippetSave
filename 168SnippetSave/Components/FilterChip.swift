//
//  FilterChip.swift
//  168SnippetSave
//

import SwiftUI

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let color: Color
    var action: () -> Void = {}

    var body: some View {
        FilterChipCell(title: title, isSelected: isSelected, color: color, action: action)
    }
}
