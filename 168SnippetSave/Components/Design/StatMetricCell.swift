//
//  StatMetricCell.swift
//  168SnippetSave
//

import SwiftUI

struct StatMetricCell: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    var compact: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 6 : 10) {
            HStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.18))
                        .frame(width: compact ? 32 : 36, height: compact ? 32 : 36)
                    Image(systemName: icon)
                        .font(.system(size: compact ? 14 : 16, weight: .semibold))
                        .foregroundColor(color)
                }
                Text(title)
                    .font(.caption)
                    .foregroundColor(.snippetMuted)
                    .lineLimit(1)
            }
            Text(value)
                .font(.system(size: compact ? 22 : 26, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .padding(compact ? 12 : 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .ideCard(accent: color, cornerRadius: 14, elevation: .raised)
    }
}
