//
//  IDEIllustrations.swift
//  168SnippetSave
//

import SwiftUI

// MARK: - Hero illustration (code editor scene)

struct HomeHeroIllustration: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.snippetKeyword.opacity(0.35), Color.clear],
                        center: .center,
                        startRadius: 20,
                        endRadius: 120
                    )
                )
                .frame(width: 200, height: 200)
                .offset(x: 40, y: -20)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.snippetString.opacity(0.25), Color.clear],
                        center: .center,
                        startRadius: 10,
                        endRadius: 90
                    )
                )
                .frame(width: 140, height: 140)
                .offset(x: -50, y: 30)

            CodeEditorWindowArt()
                .frame(width: 200, height: 140)
                .rotationEffect(.degrees(-4))
                .shadow(color: Color.black.opacity(0.4), radius: 16, y: 8)

            FloatingBracketArt(symbol: "{")
                .offset(x: -95, y: -45)
            FloatingBracketArt(symbol: "}")
                .offset(x: 100, y: 50)
                .foregroundColor(.snippetString)

            Image(systemName: "chevron.left.forwardslash.chevron.right")
                .font(.system(size: 28, weight: .light))
                .foregroundStyle(
                    LinearGradient(colors: [.snippetKeyword, .snippetString], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .offset(x: 85, y: -55)
                .opacity(0.9)
        }
        .frame(height: 180)
    }
}

struct CodeEditorWindowArt: View {
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                Circle().fill(Color.red.opacity(0.85)).frame(width: 8, height: 8)
                Circle().fill(Color.orange.opacity(0.85)).frame(width: 8, height: 8)
                Circle().fill(Color.snippetString.opacity(0.85)).frame(width: 8, height: 8)
                Spacer()
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 50, height: 6)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color.black.opacity(0.35))

            VStack(alignment: .leading, spacing: 6) {
                CodeLineArt(width: 0.9, color: .snippetKeyword)
                CodeLineArt(width: 0.7, color: .snippetString)
                CodeLineArt(width: 0.55, color: .white.opacity(0.5))
                CodeLineArt(width: 0.75, color: .snippetKeyword.opacity(0.7))
                HStack(spacing: 4) {
                    CodeLineArt(width: 0.35, color: .snippetString)
                    CodeLineArt(width: 0.25, color: .snippetKeyword)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(
                    colors: [Color.snippetCard, Color.snippetBackground.opacity(0.9)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.snippetKeyword.opacity(0.6), Color.snippetString.opacity(0.3)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        )
    }
}

struct CodeLineArt: View {
    var width: CGFloat
    var color: Color

    var body: some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(color)
            .frame(height: 6)
            .frame(maxWidth: .infinity)
            .scaleEffect(x: width, y: 1, anchor: .leading)
    }
}

struct FloatingBracketArt: View {
    let symbol: String
    var body: some View {
        Text(symbol)
            .font(.system(size: 44, weight: .bold, design: .monospaced))
            .foregroundColor(.snippetKeyword.opacity(0.5))
    }
}

// MARK: - Widget mini illustrations

enum WidgetArtStyle {
    case snippets, favorites, streak, copies, goals, folders, tags

    @ViewBuilder
    var view: some View {
        switch self {
        case .snippets: SnippetsWidgetArt()
        case .favorites: FavoritesWidgetArt()
        case .streak: StreakWidgetArt()
        case .copies: CopiesWidgetArt()
        case .goals: GoalsWidgetArt()
        case .folders: FoldersWidgetArt()
        case .tags: TagsWidgetArt()
        }
    }
}

struct SnippetsWidgetArt: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.snippetKeyword.opacity(0.2))
                .frame(width: 44, height: 52)
            VStack(spacing: 4) {
                ForEach(0..<3, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 1)
                        .fill(Color.snippetKeyword)
                        .frame(width: 28, height: 4)
                }
            }
        }
    }
}

struct FavoritesWidgetArt: View {
    var body: some View {
        ZStack {
            Image(systemName: "star.fill")
                .font(.system(size: 36))
                .foregroundStyle(
                    LinearGradient(colors: [.snippetString, .yellow], startPoint: .top, endPoint: .bottom)
                )
                .shadow(color: Color.snippetString.opacity(0.5), radius: 8)
        }
    }
}

struct StreakWidgetArt: View {
    var body: some View {
        ZStack {
            Image(systemName: "flame.fill")
                .font(.system(size: 38))
                .foregroundStyle(
                    LinearGradient(colors: [.orange, .snippetString], startPoint: .bottom, endPoint: .top)
                )
        }
    }
}

struct CopiesWidgetArt: View {
    var body: some View {
        ZStack {
            Image(systemName: "doc.on.doc.fill")
                .font(.system(size: 32))
                .foregroundColor(.snippetKeyword.opacity(0.8))
            Image(systemName: "doc.on.doc")
                .font(.system(size: 28))
                .foregroundColor(.snippetString.opacity(0.6))
                .offset(x: 8, y: 6)
        }
    }
}

struct GoalsWidgetArt: View {
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.1), lineWidth: 6)
                .frame(width: 48, height: 48)
            Circle()
                .trim(from: 0, to: 0.65)
                .stroke(
                    LinearGradient(colors: [.snippetString, .snippetKeyword], startPoint: .leading, endPoint: .trailing),
                    style: StrokeStyle(lineWidth: 6, lineCap: .round)
                )
                .frame(width: 48, height: 48)
                .rotationEffect(.degrees(-90))
        }
    }
}

struct FoldersWidgetArt: View {
    var body: some View {
        HStack(spacing: -8) {
            Image(systemName: "folder.fill")
                .font(.title2)
                .foregroundColor(.snippetKeyword)
            Image(systemName: "folder.fill")
                .font(.title3)
                .foregroundColor(.snippetString)
                .offset(y: 4)
        }
    }
}

struct TagsWidgetArt: View {
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "number")
                .font(.caption.bold())
            Image(systemName: "tag.fill")
                .font(.title3)
        }
        .foregroundStyle(
            LinearGradient(colors: [.snippetKeyword, .snippetString], startPoint: .leading, endPoint: .trailing)
        )
    }
}

struct EmptyLibraryIllustration: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "tray")
                .font(.system(size: 40, weight: .light))
                .foregroundColor(.snippetMuted)
            CodeEditorWindowArt()
                .frame(width: 120, height: 80)
                .opacity(0.6)
        }
    }
}
