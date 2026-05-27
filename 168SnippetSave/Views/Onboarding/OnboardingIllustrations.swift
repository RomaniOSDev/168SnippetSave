//
//  OnboardingIllustrations.swift
//  168SnippetSave
//

import SwiftUI

enum OnboardingIllustrationKind {
    case library
    case search
    case create
}

struct OnboardingIllustration: View {
    let kind: OnboardingIllustrationKind

    var body: some View {
        Group {
            switch kind {
            case .library: OnboardingLibraryArt()
            case .search: OnboardingSearchArt()
            case .create: OnboardingCreateArt()
            }
        }
        .frame(height: 220)
        .frame(maxWidth: .infinity)
        .drawingGroup(opaque: false)
    }
}

// MARK: - Page 1: Library grid

struct OnboardingLibraryArt: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [Color.snippetKeyword.opacity(0.3), .clear], center: .center, startRadius: 0, endRadius: 100))
                .frame(width: 200, height: 200)
                .offset(y: -10)

            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    miniCard(icon: "doc.text.fill", color: .snippetKeyword, title: "Swift")
                    miniCard(icon: "leaf.fill", color: .snippetKeyword, title: "Python")
                }
                HStack(spacing: 10) {
                    miniCard(icon: "terminal.fill", color: .snippetString, title: "Bash", highlight: true)
                    miniCard(icon: "curlybraces.square.fill", color: .snippetKeyword, title: "JSON")
                }
            }
            .rotationEffect(.degrees(-3))

            Image(systemName: "folder.fill")
                .font(.system(size: 36))
                .foregroundStyle(LinearGradient(colors: [.snippetKeyword, .snippetString], startPoint: .top, endPoint: .bottom))
                .offset(x: 110, y: -70)
        }
    }

    private func miniCard(icon: String, color: Color, title: String, highlight: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon)
                .foregroundColor(color)
            Text(title)
                .font(.caption2.weight(.bold))
                .foregroundColor(.white)
        }
        .padding(12)
        .frame(width: 100, height: 72, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(IDEGradients.cardSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(highlight ? Color.snippetString : color.opacity(0.3), lineWidth: highlight ? 1.5 : 1)
                )
        )
    }
}

// MARK: - Page 2: Search & tags

struct OnboardingSearchArt: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [Color.snippetString.opacity(0.15), .clear], center: .center, startRadius: 0, endRadius: 90))
                .frame(width: 180, height: 180)
                .offset(x: -60, y: 20)

            VStack(spacing: 14) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.snippetKeyword)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.snippetKeyword.opacity(0.3))
                        .frame(height: 10)
                    Spacer()
                }
                .padding(14)
                .frame(width: 220)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(IDEGradients.cardSurface)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.snippetKeyword.opacity(0.4), lineWidth: 1))
                )

                HStack(spacing: 8) {
                    tagPill("#swift", color: .snippetKeyword)
                    tagPill("#api", color: .snippetString)
                    tagPill("#utils", color: .snippetKeyword.opacity(0.8))
                }
            }

            Image(systemName: "tag.fill")
                .font(.system(size: 32))
                .foregroundColor(.snippetString.opacity(0.7))
                .offset(x: 100, y: 60)
        }
    }

    private func tagPill(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .foregroundColor(color)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Capsule().fill(color.opacity(0.15)))
    }
}

// MARK: - Page 3: Create snippet

struct OnboardingCreateArt: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [Color.snippetKeyword.opacity(0.35), .clear], center: .center, startRadius: 0, endRadius: 110))
                .frame(width: 220, height: 220)

            CodeEditorWindowArt()
                .frame(width: 190, height: 130)
                .rotationEffect(.degrees(2))

            ZStack {
                Circle()
                    .fill(IDEGradients.fab)
                    .frame(width: 56, height: 56)
                    .shadow(color: Color.snippetKeyword.opacity(0.5), radius: 8, y: 4)
                Image(systemName: "plus")
                    .font(.title2.weight(.bold))
                    .foregroundColor(.white)
            }
            .offset(x: 95, y: 75)
        }
    }
}
