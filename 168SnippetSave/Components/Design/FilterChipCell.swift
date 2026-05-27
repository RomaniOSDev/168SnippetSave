//
//  FilterChipCell.swift
//  168SnippetSave
//

import SwiftUI

struct FilterChipCell: View {
    let title: String
    let isSelected: Bool
    let color: Color
    var icon: String?
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let icon {
                    Image(systemName: icon)
                        .font(.caption.weight(.semibold))
                }
                Text(title)
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
            }
            .foregroundColor(isSelected ? Color.snippetBackground : color)
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(chipBackground)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var chipBackground: some View {
        if isSelected {
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [color, color.opacity(0.65)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(Capsule().stroke(Color.white.opacity(0.2), lineWidth: 1))
        } else {
            Capsule()
                .fill(IDEGradients.cardSurface)
                .overlay(Capsule().stroke(color.opacity(0.4), lineWidth: 1))
                .overlay(
                    Capsule()
                        .fill(IDEGradients.topShine)
                        .allowsHitTesting(false)
                )
        }
    }
}

struct ActiveFilterBanner: View {
    let count: Int
    let onClear: () -> Void

    var body: some View {
        HStack {
            Image(systemName: "line.3.horizontal.decrease.circle.fill")
                .foregroundStyle(IDEGradients.primaryButton)
            Text("\(count) filter(s) active")
                .font(.caption.weight(.medium))
                .foregroundColor(.white)
            Spacer()
            Button("Clear all", action: onClear)
                .font(.caption.weight(.semibold))
                .foregroundColor(.snippetString)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [Color.snippetKeyword.opacity(0.2), Color.snippetKeyword.opacity(0.08)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .overlay(Capsule().stroke(Color.snippetKeyword.opacity(0.35), lineWidth: 1))
        )
        .padding(.horizontal, 20)
    }
}
