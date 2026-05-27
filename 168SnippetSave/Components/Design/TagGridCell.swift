//
//  TagGridCell.swift
//  168SnippetSave
//

import SwiftUI

struct TagGridCell: View {
    let tag: String
    let count: Int
    let isSelected: Bool
    let color: Color
    let category: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("#")
                    .font(.title3.weight(.light))
                    .foregroundColor(color.opacity(0.7))
                Text(tag)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Spacer()
                Text("\(count)")
                    .font(.caption.weight(.bold))
                    .foregroundColor(isSelected ? Color.snippetBackground : color)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(isSelected ? color : color.opacity(0.2)))
            }

            HStack(spacing: 6) {
                Image(systemName: "folder")
                    .font(.caption2)
                Text(category)
                    .font(.caption2)
            }
            .foregroundColor(.snippetMuted)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .ideCard(accent: color, isSelected: isSelected, cornerRadius: 14, elevation: isSelected ? .raised : .list)
    }
}

struct CategoryLegendCell: View {
    let category: TagCategory

    var color: Color {
        Color(hex: category.defaultColorHex) ?? .snippetKeyword
    }

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: category.icon)
                .font(.caption.weight(.semibold))
            Text(category.rawValue)
                .font(.caption.weight(.medium))
        }
        .foregroundColor(color)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(color.opacity(0.12))
                .overlay(Capsule().stroke(color.opacity(0.3), lineWidth: 1))
        )
    }
}
