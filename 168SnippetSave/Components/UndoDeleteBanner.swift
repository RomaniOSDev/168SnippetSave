//
//  UndoDeleteBanner.swift
//  168SnippetSave
//

import SwiftUI

struct UndoDeleteBanner: View {
    let onUndo: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "trash.circle.fill")
                .font(.title3)
                .foregroundColor(.snippetString)
            Text("Snippet deleted")
                .font(.subheadline.weight(.medium))
                .foregroundColor(.white)
            Spacer()
            Button("Undo", action: onUndo)
                .font(.subheadline.weight(.bold))
                .foregroundColor(.snippetBackground)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Capsule().fill(Color.snippetString))
        }
        .padding(16)
        .ideCard(accent: .snippetString, cornerRadius: 14, elevation: .raised)
        .padding(.horizontal, 20)
    }
}
