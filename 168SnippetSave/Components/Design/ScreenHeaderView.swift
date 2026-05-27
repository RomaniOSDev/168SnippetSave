//
//  ScreenHeaderView.swift
//  168SnippetSave
//

import SwiftUI

struct ScreenHeaderView: View {
    let title: String
    let subtitle: String
    var accent: Color = .snippetKeyword
    var trailing: AnyView?

    init(title: String, subtitle: String, accent: Color = .snippetKeyword, @ViewBuilder trailing: () -> some View = { EmptyView() }) {
        self.title = title
        self.subtitle = subtitle
        self.accent = accent
        self.trailing = AnyView(trailing())
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            IDEGlassStrip(accent: accent)
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, accent.opacity(0.85)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .shadow(color: accent.opacity(0.35), radius: 0, y: 0)
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundColor(.snippetMuted)
                }
                Spacer(minLength: 8)
                trailing
            }
            .padding(.horizontal, 20)
        }
        .padding(.top, 8)
    }
}

struct IconToolbarButton: View {
    let icon: String
    let action: () -> Void
    var badge: Int = 0

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .topTrailing) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, Color.snippetKeyword.opacity(0.9)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(IDEGradients.cardSurface)
                            .overlay(Circle().fill(IDEGradients.topShine))
                            .overlay(Circle().stroke(Color.snippetKeyword.opacity(0.4), lineWidth: 1))
                    )
                    .compositingGroup()
                    .shadow(color: Color.black.opacity(0.2), radius: 4, y: 2)

                if badge > 0 {
                    Text("\(badge)")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.snippetBackground)
                        .padding(4)
                        .background(Circle().fill(Color.snippetString))
                        .offset(x: 4, y: -4)
                }
            }
        }
        .buttonStyle(.plain)
    }
}
