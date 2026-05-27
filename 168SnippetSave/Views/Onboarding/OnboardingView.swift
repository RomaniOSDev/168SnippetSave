//
//  OnboardingView.swift
//  168SnippetSave
//

import SwiftUI

private struct OnboardingPageData: Identifiable {
    let id: Int
    let title: String
    let subtitle: String
    let illustration: OnboardingIllustrationKind
    let accent: Color
}

struct OnboardingView: View {
    let onFinish: () -> Void

    @State private var currentPage = 0

    private let pages: [OnboardingPageData] = [
        OnboardingPageData(
            id: 0,
            title: "Your code library",
            subtitle: "Store snippets in one place — sorted by language, folder, and favorites.",
            illustration: .library,
            accent: .snippetKeyword
        ),
        OnboardingPageData(
            id: 1,
            title: "Find in seconds",
            subtitle: "Search by title or code, filter with tags, and jump to what you need.",
            illustration: .search,
            accent: .snippetString
        ),
        OnboardingPageData(
            id: 2,
            title: "Ready to build",
            subtitle: "Create your first snippet, use templates, and copy code with one tap.",
            illustration: .create,
            accent: .snippetKeyword
        )
    ]

    var body: some View {
        ZStack {
            IDEScreenBackground()

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    if currentPage < pages.count - 1 {
                        Button("Skip", action: finish)
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(.snippetMuted)
                            .padding(.horizontal, 20)
                            .padding(.top, 12)
                    }
                }
                .frame(height: 44)

                TabView(selection: $currentPage) {
                    ForEach(pages) { page in
                        OnboardingPageView(page: page)
                            .tag(page.id)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.25), value: currentPage)

                pageIndicator
                    .padding(.bottom, 20)

                actionButton
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
            }
        }
    }

    private var pageIndicator: some View {
        HStack(spacing: 8) {
            ForEach(pages) { page in
                Capsule()
                    .fill(currentPage == page.id ? Color.snippetKeyword : Color.white.opacity(0.2))
                    .frame(width: currentPage == page.id ? 24 : 8, height: 8)
                    .animation(.easeInOut(duration: 0.2), value: currentPage)
            }
        }
    }

    private var actionButton: some View {
        Button(action: primaryAction) {
            HStack(spacing: 8) {
                Text(currentPage == pages.count - 1 ? "Get Started" : "Continue")
                    .font(.headline)
                Image(systemName: currentPage == pages.count - 1 ? "arrow.right.circle.fill" : "arrow.right")
                    .font(.headline)
            }
            .foregroundColor(Color.snippetBackground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(IDEGradients.primaryButton)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(IDEGradients.topShine)
                            .allowsHitTesting(false)
                    )
            }
            .compositingGroup()
            .shadow(color: Color.snippetKeyword.opacity(0.35), radius: 10, y: 4)
        }
        .buttonStyle(.plain)
    }

    private func primaryAction() {
        if currentPage < pages.count - 1 {
            currentPage += 1
        } else {
            finish()
        }
    }

    private func finish() {
        OnboardingStorage.markCompleted()
        onFinish()
    }
}

// MARK: - Single page

private struct OnboardingPageView: View {
    let page: OnboardingPageData

    var body: some View {
        VStack(spacing: 28) {
            OnboardingIllustration(kind: page.illustration)
                .padding(.horizontal, 24)

            VStack(spacing: 12) {
                Text(page.title)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, page.accent],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .multilineTextAlignment(.center)

                Text(page.subtitle)
                    .font(.body)
                    .foregroundColor(.snippetMuted)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 32)
            }

            Spacer(minLength: 0)
        }
        .padding(.top, 8)
    }
}

#Preview {
    OnboardingView(onFinish: {})
}
