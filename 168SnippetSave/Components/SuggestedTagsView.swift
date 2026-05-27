//
//  SuggestedTagsView.swift
//  168SnippetSave
//

import SwiftUI

struct SuggestedTagsView: View {
    let suggestions: [String]
    let onSelect: (String) -> Void

    var body: some View {
        if !suggestions.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text("Suggested tags")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.snippetMuted)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(suggestions, id: \.self) { tag in
                            Button { onSelect(tag) } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: "plus")
                                        .font(.caption2.weight(.bold))
                                    Text(tag)
                                        .font(.caption.weight(.medium))
                                }
                                .foregroundColor(.snippetKeyword)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(
                                    Capsule()
                                        .fill(Color.snippetKeyword.opacity(0.12))
                                        .overlay(Capsule().stroke(Color.snippetKeyword.opacity(0.35), lineWidth: 1))
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }
}
