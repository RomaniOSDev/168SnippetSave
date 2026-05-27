//
//  PanelCells.swift
//  168SnippetSave
//

import SwiftUI

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var buttonTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: icon)
                .font(.system(size: 48, weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.snippetKeyword, .snippetString.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundColor(.white)
            Text(message)
                .font(.subheadline)
                .foregroundColor(.snippetMuted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            if let buttonTitle, let action {
                Button(action: action) {
                    Text(buttonTitle)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.snippetBackground)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color.snippetKeyword))
                }
            }
        }
        .padding(40)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(IDEGradients.cardSurface.opacity(0.5))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.snippetBorder, lineWidth: 1))
        )
        .padding(.horizontal, 20)
    }
}

struct SectionHeaderView: View {
    let title: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.snippetMuted)
                .textCase(.uppercase)
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.snippetKeyword)
            }
        }
        .padding(.horizontal, 20)
    }
}

struct InfoPanel<Content: View>: View {
    let title: String
    var accent: Color = .snippetKeyword
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.headline)
                .foregroundColor(.white)
            content()
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .ideCard(accent: accent, cornerRadius: 16, elevation: .raised)
    }
}

struct ToolActionCell: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 48, height: 48)
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(color)
                }
                Text(title)
                    .font(.caption.weight(.medium))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .ideCard(accent: color, cornerRadius: 14, elevation: .list)
        }
        .buttonStyle(.plain)
    }
}

struct RankingCell: View {
    let rank: Int
    let title: String
    let subtitle: String
    let value: String
    var accent: Color = .snippetKeyword

    var body: some View {
        HStack(spacing: 14) {
            Text("\(rank)")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(rank <= 3 ? .snippetBackground : .snippetMuted)
                .frame(width: 28, height: 28)
                .background(
                    Circle().fill(rank <= 3 ? accent : Color.white.opacity(0.08))
                )

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.snippetMuted)
            }

            Spacer()

            Text(value)
                .font(.subheadline.weight(.bold))
                .foregroundColor(.snippetString)
        }
        .padding(14)
        .ideCard(accent: accent.opacity(0.5), cornerRadius: 12, elevation: .list)
    }
}

struct GoalProgressCell: View {
    let title: String
    let current: Int
    let target: Int
    let progress: Double
    var color: Color = .snippetString

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white)
                Spacer()
                Text("\(current) / \(target)")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(color)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.08))
                    Capsule()
                        .fill(LinearGradient(colors: [color, color.opacity(0.6)], startPoint: .leading, endPoint: .trailing))
                        .frame(width: geo.size.width * progress)
                }
            }
            .frame(height: 8)
        }
    }
}

struct StreakHeroCell: View {
    let days: Int

    var body: some View {
        HStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.snippetString.opacity(0.4), Color.clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 50
                        )
                    )
                    .frame(width: 80, height: 80)
                Image(systemName: "flame.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(
                        LinearGradient(colors: [.snippetString, .orange], startPoint: .top, endPoint: .bottom)
                    )
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("\(days)")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("day streak")
                    .font(.subheadline)
                    .foregroundColor(.snippetMuted)
                Text("Keep copying & editing snippets")
                    .font(.caption)
                    .foregroundColor(.snippetString.opacity(0.8))
            }
            Spacer()
        }
        .padding(20)
        .ideCard(accent: .snippetString, cornerRadius: 18, elevation: .hero)
    }
}

struct IDEFloatingButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 60, height: 60)
                .background(
                    Circle()
                        .fill(IDEGradients.fab)
                        .overlay(Circle().fill(IDEGradients.topShine).allowsHitTesting(false))
                        .overlay(Circle().stroke(Color.white.opacity(0.25), lineWidth: 1))
                )
                .compositingGroup()
                .shadow(color: Color.snippetKeyword.opacity(0.45), radius: 10, y: 5)
        }
        .buttonStyle(.plain)
    }
}

struct LayoutToggleCell: View {
    @Binding var isGrid: Bool

    var body: some View {
        HStack(spacing: 4) {
            layoutButton(icon: "square.grid.2x2", grid: true)
            layoutButton(icon: "list.bullet", grid: false)
        }
        .padding(4)
        .background(
            Capsule()
                .fill(IDEGradients.cardSurface)
                .overlay(Capsule().stroke(Color.snippetBorder, lineWidth: 1))
        )
    }

    private func layoutButton(icon: String, grid: Bool) -> some View {
        Button { isGrid = grid } label: {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(isGrid == grid ? .snippetBackground : .snippetMuted)
                .frame(width: 36, height: 32)
                .background {
                    if isGrid == grid {
                        Capsule().fill(IDEGradients.primaryButton)
                    } else {
                        Capsule().fill(Color.clear)
                    }
                }
        }
        .buttonStyle(.plain)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    var filled = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundColor(filled ? Color.snippetBackground : Color.snippetKeyword)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                Group {
                    if filled {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(IDEGradients.primaryButton)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(IDEGradients.topShine)
                                    .allowsHitTesting(false)
                            )
                    } else {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color.snippetKeyword, lineWidth: 1.5)
                    }
                }
            )
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}
