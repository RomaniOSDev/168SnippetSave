//
//  AddFormComponents.swift
//  168SnippetSave
//

import SwiftUI

// MARK: - Section wrapper

struct AddFormSection<Content: View>: View {
    let title: String
    var icon: String?
    var accent: Color = .snippetKeyword
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(accent)
                }
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
            }

            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .ideCard(accent: accent, cornerRadius: 16, elevation: .raised)
    }
}

// MARK: - Text field

struct AddFormTextField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String = "pencil"

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.snippetKeyword)
                .frame(width: 22)
            TextField(placeholder, text: $text)
                .foregroundColor(.white)
                .font(.body)
        }
        .padding(14)
        .background(fieldBackground)
    }

    private var fieldBackground: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(Color.black.opacity(0.22))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color.snippetKeyword.opacity(0.2), lineWidth: 1)
            )
    }
}

// MARK: - Code editor block

struct AddFormCodeEditor: View {
    @Binding var code: String
    var language: ProgrammingLanguage

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                LanguageIconBadge(language: language, size: 28)
                Text(language.rawValue)
                    .font(.caption.weight(.medium))
                    .foregroundColor(.snippetMuted)
                Spacer()
                Text("\(code.components(separatedBy: .newlines).count) lines")
                    .font(.caption2)
                    .foregroundColor(.snippetMuted)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color.white.opacity(0.06)))
            }

            ZStack(alignment: .topLeading) {
                if code.isEmpty {
                    Text("// Paste or type your code here…")
                        .font(.system(.body, design: .monospaced))
                        .foregroundColor(.snippetMuted.opacity(0.6))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 16)
                        .allowsHitTesting(false)
                }

                TextEditor(text: $code)
                    .font(.system(size: 14, design: .monospaced))
                    .foregroundColor(.snippetString)
                    .scrollContentBackground(.hidden)
                    .padding(10)
                    .frame(minHeight: 200)
            }
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.black.opacity(0.4), Color.snippetKeyword.opacity(0.06)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color.snippetKeyword.opacity(0.25), lineWidth: 1)
                    )
            )
        }
    }
}

// MARK: - Language grid

struct AddLanguagePicker: View {
    @Binding var selection: ProgrammingLanguage

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(ProgrammingLanguage.allCases, id: \.self) { lang in
                    Button {
                        selection = lang
                    } label: {
                        VStack(spacing: 6) {
                            LanguageIconBadge(language: lang, size: 40)
                            Text(lang.rawValue)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(selection == lang ? .white : .snippetMuted)
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(selection == lang ? lang.color.opacity(0.2) : Color.clear)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(selection == lang ? lang.color : Color.clear, lineWidth: 1.5)
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

// MARK: - Collection picker

struct AddCollectionPicker: View {
    @Binding var selection: UUID?
    let collections: [SnippetCollection]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                collectionChip(name: "None", icon: "tray", color: .snippetMuted, id: nil)
                ForEach(collections) { collection in
                    collectionChip(
                        name: collection.name,
                        icon: collection.icon,
                        color: collection.color,
                        id: collection.id
                    )
                }
            }
        }
    }

    private func collectionChip(name: String, icon: String, color: Color, id: UUID?) -> some View {
        Button { selection = id } label: {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.caption.weight(.semibold))
                Text(name)
                    .font(.caption.weight(.semibold))
            }
            .foregroundColor(selection == id ? Color.snippetBackground : color)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background {
                Capsule()
                    .fill(
                        selection == id
                            ? LinearGradient(colors: [color, color.opacity(0.7)], startPoint: .leading, endPoint: .trailing)
                            : IDEGradients.cardSurface
                    )
                    .overlay(Capsule().stroke(color.opacity(selection == id ? 0 : 0.4), lineWidth: 1))
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Favorite toggle card

struct AddFavoriteToggle: View {
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            HStack(spacing: 12) {
                Image(systemName: isOn ? "star.fill" : "star")
                    .font(.title2)
                    .foregroundStyle(
                        isOn
                            ? LinearGradient(colors: [.snippetString, .yellow], startPoint: .top, endPoint: .bottom)
                            : LinearGradient(colors: [.snippetMuted, .snippetMuted], startPoint: .top, endPoint: .bottom)
                    )
                VStack(alignment: .leading, spacing: 2) {
                    Text("Add to Favorites")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.white)
                    Text("Quick access from the Favorites tab")
                        .font(.caption)
                        .foregroundColor(.snippetMuted)
                }
            }
        }
        .tint(.snippetString)
    }
}

// MARK: - Template quick pick

struct AddTemplateBanner: View {
    let onBrowseAll: () -> Void
    let onSelect: (SnippetTemplate) -> Void

    private var featured: [SnippetTemplate] {
        Array(SnippetTemplates.all.prefix(4))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Start from template", systemImage: "doc.badge.plus")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.snippetKeyword)
                Spacer()
                Button("See all", action: onBrowseAll)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.snippetString)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(featured) { template in
                        Button { onSelect(template) } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                LanguageIconBadge(language: template.language, size: 32)
                                Text(template.name)
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(.white)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                                Text(template.language.rawValue)
                                    .font(.caption2)
                                    .foregroundColor(.snippetMuted)
                            }
                            .frame(width: 120, alignment: .leading)
                            .padding(12)
                            .ideCard(accent: template.language.color, cornerRadius: 14, elevation: .list)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(16)
        .ideCard(accent: .snippetKeyword, cornerRadius: 16, elevation: .raised)
    }
}

// MARK: - Header

struct AddFormHeader: View {
    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text("New Snippet")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, Color.snippetKeyword],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                Text("Save code you reuse often")
                    .font(.caption)
                    .foregroundColor(.snippetMuted)
            }
            Spacer()
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(IDEGradients.cardSurfaceAccent)
                    .frame(width: 72, height: 72)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.snippetKeyword.opacity(0.4), lineWidth: 1)
                    )
                Image(systemName: "plus.rectangle.on.rectangle.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.snippetKeyword, .snippetString.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
        }
        .padding(.horizontal, 4)
    }
}
