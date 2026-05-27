//
//  SnippetListCell.swift
//  168SnippetSave
//

import SwiftUI

struct SnippetListCell: View {
    let snippet: CodeSnippet
    var collection: SnippetCollection?
    var tagColor: Color = .snippetKeyword
    var style: ListCellStyle = .standard

    enum ListCellStyle {
        case standard
        case favorite
        case tagged
    }

    var accent: Color {
        switch style {
        case .favorite: return .snippetString
        case .tagged: return tagColor
        case .standard: return snippet.language.color
        }
    }

    var body: some View {
        HStack(spacing: 14) {
            LanguageIconBadge(language: snippet.language, size: 52)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(snippet.title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)

                    if snippet.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundColor(.snippetString)
                    }
                }

                HStack(spacing: 8) {
                    Text(snippet.language.rawValue)
                        .font(.caption)
                        .foregroundColor(.snippetMuted)

                    if let collection {
                        Text("•")
                            .foregroundColor(.snippetMuted)
                        Label(collection.name, systemImage: collection.icon)
                            .font(.caption2)
                            .foregroundColor(collection.color)
                    }
                }

                Text(snippet.preview)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(.snippetString.opacity(0.85))
                    .lineLimit(1)
            }

            Spacer(minLength: 0)

            VStack(alignment: .trailing, spacing: 8) {
                UsageBadge(count: snippet.usageCount)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.snippetMuted.opacity(0.6))
            }
        }
        .padding(16)
        .ideCard(accent: accent, cornerRadius: 16, elevation: .list)
    }
}

struct QuickAccessCell: View {
    let snippet: CodeSnippet
    let rank: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("#\(rank)")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(.snippetBackground)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color.snippetString))

                Spacer()
                UsageBadge(count: snippet.usageCount)
            }

            Text(snippet.title)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.white)
                .lineLimit(2)
                .multilineTextAlignment(.leading)

            LanguageIconBadge(language: snippet.language, size: 32)
        }
        .padding(14)
        .frame(width: 150, alignment: .leading)
        .ideCard(accent: .snippetString, cornerRadius: 14, elevation: .list)
    }
}
