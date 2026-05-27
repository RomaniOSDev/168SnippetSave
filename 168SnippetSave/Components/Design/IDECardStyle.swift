//
//  IDECardStyle.swift
//  168SnippetSave
//

import SwiftUI

// MARK: - Card surface (no shadow — cheap to paint in lists)

struct IDECardSurface: View {
    var accent: Color = .snippetKeyword
    var isSelected: Bool = false
    var cornerRadius: CGFloat = 16
    var elevation: IDEElevation = .list

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
    }

    var body: some View {
        ZStack {
            shape
                .fill(isSelected || elevation == .hero ? IDEGradients.cardSurfaceAccent : IDEGradients.cardSurface)

            if elevation != .flat {
                shape
                    .fill(IDEGradients.topShine)
                    .allowsHitTesting(false)
            }

            if elevation == .hero {
                shape
                    .stroke(IDEGradients.accentBorder(accent), lineWidth: 1.5)
                    .allowsHitTesting(false)
            } else {
                shape
                    .stroke(
                        isSelected ? accent.opacity(0.85) : Color.snippetBorder,
                        lineWidth: isSelected ? 1.5 : 1
                    )
                    .allowsHitTesting(false)
            }
        }
    }
}

// MARK: - Card modifier (shadow only for raised/hero)

struct IDECardStyle: ViewModifier {
    var accent: Color = .snippetKeyword
    var isSelected: Bool = false
    var cornerRadius: CGFloat = 16
    var elevation: IDEElevation = .raised

    private var shadow: (color: Color, radius: CGFloat, y: CGFloat) {
        switch elevation {
        case .flat, .list: return IDEShadowStyle.list
        case .raised: return IDEShadowStyle.raised
        case .hero: return IDEShadowStyle.hero
        }
    }

    func body(content: Content) -> some View {
        content
            .background(
                IDECardSurface(
                    accent: accent,
                    isSelected: isSelected,
                    cornerRadius: cornerRadius,
                    elevation: elevation
                )
            )
            .modifier(ConditionalShadow(shadow: shadow, enabled: elevation == .raised || elevation == .hero))
    }
}

/// Applies a single shadow inside `compositingGroup` so the GPU rasterizes once.
private struct ConditionalShadow: ViewModifier {
    let shadow: (color: Color, radius: CGFloat, y: CGFloat)
    let enabled: Bool

    func body(content: Content) -> some View {
        if enabled {
            content
                .compositingGroup()
                .shadow(color: shadow.color, radius: shadow.radius, y: shadow.y)
        } else {
            content
        }
    }
}

extension View {
    func ideCard(
        accent: Color = .snippetKeyword,
        isSelected: Bool = false,
        cornerRadius: CGFloat = 16,
        elevation: IDEElevation = .raised
    ) -> some View {
        modifier(IDECardStyle(
            accent: accent,
            isSelected: isSelected,
            cornerRadius: cornerRadius,
            elevation: elevation
        ))
    }
}

// MARK: - Screen background (static layers, no blur)

struct IDEScreenBackground: View {
    var body: some View {
        ZStack {
            Color.snippetBackground

            // Static glow orbs — no blur, no animation
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.snippetKeyword.opacity(0.22), Color.clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 180
                    )
                )
                .frame(width: 360, height: 360)
                .offset(x: -120, y: -200)
                .allowsHitTesting(false)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.snippetString.opacity(0.08), Color.clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 160
                    )
                )
                .frame(width: 320, height: 320)
                .offset(x: 140, y: 320)
                .allowsHitTesting(false)

            LinearGradient(
                colors: [
                    Color.snippetKeyword.opacity(0.06),
                    Color.clear,
                    Color.snippetBackground.opacity(0.5)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)
        }
        .ignoresSafeArea()
    }
}

// MARK: - Glass strip under section headers

struct IDEGlassStrip: View {
    var accent: Color = .snippetKeyword

    var body: some View {
        RoundedRectangle(cornerRadius: 2, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [accent.opacity(0.8), accent.opacity(0.1)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 3)
            .padding(.horizontal, 20)
    }
}
