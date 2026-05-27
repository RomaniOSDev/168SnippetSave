//
//  SnippetGridCell.swift
//  168SnippetSave
//

import SwiftUI

struct SnippetGridCell: View {
    let snippet: CodeSnippet
    var collection: SnippetCollection?
    var tagColors: [String: Color] = [:]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 10) {
                LanguageIconBadge(language: snippet.language, size: 44)

                VStack(alignment: .leading, spacing: 4) {
                    Text(snippet.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    Text(snippet.language.rawValue)
                        .font(.caption2)
                        .foregroundColor(.snippetMuted)
                }

                Spacer(minLength: 0)

                if snippet.isFavorite {
                    Image(systemName: "star.fill")
                        .font(.caption)
                        .foregroundColor(.snippetString)
                        .padding(6)
                        .background(Circle().fill(Color.snippetString.opacity(0.15)))
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 14)

            if let collection {
                HStack(spacing: 5) {
                    Image(systemName: collection.icon)
                        .font(.system(size: 10, weight: .semibold))
                    Text(collection.name)
                        .font(.caption2.weight(.medium))
                }
                .foregroundColor(collection.color)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Capsule().fill(collection.color.opacity(0.15)))
                .padding(.horizontal, 14)
                .padding(.top, 8)
            }

            CodePreviewStrip(text: snippet.preview)
                .padding(.horizontal, 14)
                .padding(.top, 10)

            Divider()
                .background(Color.snippetBorder)
                .padding(.top, 10)

            HStack(spacing: 8) {
                if !snippet.tags.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(snippet.tags.prefix(2), id: \.self) { tag in
                            TagPill(text: tag, color: tagColors[tag] ?? .snippetKeyword, compact: true)
                        }
                        if snippet.tags.count > 2 {
                            Text("+\(snippet.tags.count - 2)")
                                .font(.caption2)
                                .foregroundColor(.snippetMuted)
                        }
                    }
                }
                Spacer()
                UsageBadge(count: snippet.usageCount)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
        }
        .ideCard(
            accent: snippet.isFavorite ? .snippetString : snippet.language.color,
            isSelected: snippet.isFavorite,
            cornerRadius: 16,
            elevation: .list
        )
    }
}

struct LanguageIconBadge: View {
    let language: ProgrammingLanguage
    var size: CGFloat = 40

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [language.color.opacity(0.4), language.color.opacity(0.06)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .overlay(
                    RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                        .fill(IDEGradients.topShine)
                        .allowsHitTesting(false)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                        .stroke(language.color.opacity(0.55), lineWidth: 1)
                )
            Image(systemName: language.icon)
                .font(.system(size: size * 0.38, weight: .semibold))
                .foregroundColor(language.color)
        }
    }
}

struct CodePreviewStrip: View {
    let text: String

    var body: some View {
        HStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.snippetKeyword)
                .frame(width: 3)
            Text(text)
                .font(.system(size: 11, design: .monospaced))
                .foregroundColor(.snippetString.opacity(0.9))
                .lineLimit(2)
                .padding(.leading, 10)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.black.opacity(0.35), Color.snippetKeyword.opacity(0.08)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(Color.snippetKeyword.opacity(0.15), lineWidth: 1)
                )
        )
    }
}

struct UsageBadge: View {
    let count: Int

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "doc.on.doc")
                .font(.system(size: 10, weight: .semibold))
            Text("\(count)")
                .font(.caption2.weight(.semibold))
        }
        .foregroundColor(.snippetMuted)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Capsule().fill(Color.white.opacity(0.06)))
    }
}

struct TagPill: View {
    let text: String
    var color: Color = .snippetKeyword
    var compact: Bool = false

    var body: some View {
        Text("#\(text)")
            .font(compact ? .caption2.weight(.medium) : .caption.weight(.medium))
            .foregroundColor(color)
            .padding(.horizontal, compact ? 6 : 10)
            .padding(.vertical, compact ? 3 : 5)
            .background(Capsule().fill(color.opacity(0.15)))
    }
}
