//
//  IDESearchBar.swift
//  168SnippetSave
//

import SwiftUI

struct IDESearchBar: View {
    @Binding var text: String
    var placeholder: String = "Search by title or code"
    var showHistory: Bool
    var onHistoryTap: () -> Void
    var onSubmit: () -> Void
    var historyContent: AnyView?

    init(
        text: Binding<String>,
        placeholder: String = "Search by title or code",
        showHistory: Bool = false,
        onHistoryTap: @escaping () -> Void = {},
        onSubmit: @escaping () -> Void = {},
        @ViewBuilder historyContent: () -> some View = { EmptyView() }
    ) {
        _text = text
        self.placeholder = placeholder
        self.showHistory = showHistory
        self.onHistoryTap = onHistoryTap
        self.onSubmit = onSubmit
        self.historyContent = AnyView(historyContent())
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.snippetKeyword)
                    .font(.system(size: 16, weight: .semibold))

                TextField(placeholder, text: $text)
                    .foregroundColor(.white)
                    .font(.body)
                    .submitLabel(.search)
                    .onSubmit(onSubmit)

                if !text.isEmpty {
                    Button { text = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.snippetMuted)
                    }
                }

                if showHistory {
                    Button(action: onHistoryTap) {
                        Image(systemName: "clock.arrow.circlepath")
                            .foregroundColor(.snippetKeyword)
                            .font(.system(size: 16, weight: .semibold))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .ideCard(accent: .snippetKeyword, cornerRadius: 14, elevation: .raised)

            historyContent
        }
        .padding(.horizontal, 20)
    }
}

struct HistoryChipCell: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: "clock")
                    .font(.caption2)
                Text(title)
                    .font(.caption)
                    .lineLimit(1)
            }
            .foregroundColor(.snippetKeyword)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(Color.snippetKeyword.opacity(0.12))
                    .overlay(Capsule().stroke(Color.snippetKeyword.opacity(0.25), lineWidth: 1))
            )
        }
        .buttonStyle(.plain)
    }
}
