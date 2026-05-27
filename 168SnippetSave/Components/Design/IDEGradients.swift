//
//  IDEGradients.swift
//  168SnippetSave
//

import SwiftUI

/// Cached gradient definitions — created once, reused across the app.
enum IDEGradients {
    static let cardSurface = LinearGradient(
        colors: [
            Color(red: 0.11, green: 0.18, blue: 0.24),
            Color(red: 0.08, green: 0.13, blue: 0.17)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let cardSurfaceAccent = LinearGradient(
        colors: [
            Color(red: 0.12, green: 0.22, blue: 0.30),
            Color(red: 0.08, green: 0.14, blue: 0.18)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let topShine = LinearGradient(
        colors: [Color.white.opacity(0.14), Color.white.opacity(0.02), Color.clear],
        startPoint: .top,
        endPoint: .bottom
    )

    static let primaryButton = LinearGradient(
        colors: [Color.snippetKeyword, Color.snippetKeyword.opacity(0.72)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let fab = LinearGradient(
        colors: [Color.snippetKeyword, Color(red: 0.05, green: 0.35, blue: 0.72)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static func accentBorder(_ accent: Color) -> LinearGradient {
        LinearGradient(
            colors: [accent.opacity(0.7), accent.opacity(0.15), Color.snippetBorder],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

enum IDEElevation: Equatable {
    /// Border only — chips, compact controls.
    case flat
    /// Gradient + shine, no shadow — scroll lists & grids.
    case list
    /// One rasterized shadow — panels & widgets.
    case raised
    /// Stronger depth — hero banners only.
    case hero
}

enum IDEShadowStyle {
    static let list: (color: Color, radius: CGFloat, y: CGFloat) = (.clear, 0, 0)
    static let raised: (color: Color, radius: CGFloat, y: CGFloat) = (Color.black.opacity(0.28), 8, 4)
    static let hero: (color: Color, radius: CGFloat, y: CGFloat) = (Color.black.opacity(0.38), 14, 8)
}
