//
//  AddSnippetView.swift
//  168SnippetSave
//

import SwiftUI

struct AddSnippetView: View {
    @ObservedObject var viewModel: SnippetSaveViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var code = ""
    @State private var language: ProgrammingLanguage = .swift
    @State private var tagsString = ""
    @State private var description = ""
    @State private var isFavorite = false
    @State private var collectionId: UUID?
    @State private var showTemplates = false

    private var parsedTags: [String] {
        tagsString
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    private var suggestions: [String] {
        viewModel.suggestedTags(title: title, language: language, code: code, existing: parsedTags)
    }

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                IDEScreenBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        AddFormHeader()

                        AddTemplateBanner(
                            onBrowseAll: { showTemplates = true },
                            onSelect: { applyTemplate($0) }
                        )

                        AddFormSection(title: "Details", icon: "textformat", accent: .snippetKeyword) {
                            AddFormTextField(placeholder: "Snippet title", text: $title, icon: "character.textbox")

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Language")
                                    .font(.caption.weight(.medium))
                                    .foregroundColor(.snippetMuted)
                                AddLanguagePicker(selection: $language)
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Folder")
                                    .font(.caption.weight(.medium))
                                    .foregroundColor(.snippetMuted)
                                AddCollectionPicker(selection: $collectionId, collections: viewModel.collections)
                            }
                        }

                        AddFormSection(title: "Code", icon: "chevron.left.forwardslash.chevron.right", accent: language.color) {
                            AddFormCodeEditor(code: $code, language: language)
                        }

                        AddFormSection(title: "Tags", icon: "tag.fill", accent: .snippetKeyword) {
                            AddFormTextField(
                                placeholder: "Tags separated by commas",
                                text: $tagsString,
                                icon: "number"
                            )
                            SuggestedTagsView(suggestions: suggestions) { tag in
                                if tagsString.isEmpty {
                                    tagsString = tag
                                } else {
                                    tagsString += ", \(tag)"
                                }
                            }
                        }

                        AddFormSection(title: "Description", icon: "text.alignleft", accent: .snippetMuted) {
                            ZStack(alignment: .topLeading) {
                                if description.isEmpty {
                                    Text("Optional notes about this snippet…")
                                        .font(.subheadline)
                                        .foregroundColor(.snippetMuted.opacity(0.6))
                                        .padding(14)
                                        .allowsHitTesting(false)
                                }
                                TextEditor(text: $description)
                                    .foregroundColor(.white)
                                    .scrollContentBackground(.hidden)
                                    .frame(minHeight: 88)
                                    .padding(8)
                            }
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(Color.black.opacity(0.22))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.snippetBorder, lineWidth: 1)
                                    )
                            )
                        }

                        AddFormSection(title: "Favorite", icon: "star.fill", accent: .snippetString) {
                            AddFavoriteToggle(isOn: $isFavorite)
                        }

                        saveButton
                            .padding(.top, 4)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 40)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar(content: {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.snippetKeyword)
                }
            })
            .sheet(isPresented: $showTemplates) {
                TemplatePickerSheet(language: language) { template in
                    applyTemplate(template)
                    showTemplates = false
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    private var saveButton: some View {
        Button(action: saveSnippet) {
            HStack(spacing: 10) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title3)
                Text("Save Snippet")
                    .font(.headline)
            }
            .foregroundColor(canSave ? Color.snippetBackground : Color.snippetMuted)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(canSave ? IDEGradients.primaryButton : LinearGradient(colors: [Color.white.opacity(0.08), Color.white.opacity(0.04)], startPoint: .top, endPoint: .bottom))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(IDEGradients.topShine)
                            .allowsHitTesting(false)
                    )
            }
            .compositingGroup()
            .shadow(color: canSave ? Color.snippetKeyword.opacity(0.4) : .clear, radius: 10, y: 4)
        }
        .disabled(!canSave)
        .buttonStyle(.plain)
    }

    private func applyTemplate(_ template: SnippetTemplate) {
        language = template.language
        code = template.code
        if title.isEmpty { title = template.name }
        let existing = Set(parsedTags)
        let newTags = template.suggestedTags.filter { !existing.contains($0) }
        if !newTags.isEmpty {
            tagsString = (parsedTags + newTags).joined(separator: ", ")
        }
    }

    private func saveSnippet() {
        let now = Date()
        let snippet = CodeSnippet(
            id: UUID(),
            title: title.trimmingCharacters(in: .whitespaces),
            code: code,
            language: language,
            tags: parsedTags,
            description: description,
            isFavorite: isFavorite,
            creationDate: now,
            lastModifiedDate: now,
            usageCount: 0,
            collectionId: collectionId
        )
        for tag in parsedTags where viewModel.tagMetadata[tag] == nil {
            viewModel.setTagMetadata(tag, category: .other)
        }
        viewModel.addSnippet(snippet)
        dismiss()
    }
}

// MARK: - Template picker sheet

struct TemplatePickerSheet: View {
    let language: ProgrammingLanguage
    let onSelect: (SnippetTemplate) -> Void
    @Environment(\.dismiss) private var dismiss

    private var grouped: [(ProgrammingLanguage, [SnippetTemplate])] {
        let dict = Dictionary(grouping: SnippetTemplates.all, by: \.language)
        return dict.map { ($0.key, $0.value) }.sorted { $0.0.rawValue < $1.0.rawValue }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                IDEScreenBackground()

                ScrollView {
                    VStack(spacing: 20) {
                        ForEach(grouped, id: \.0) { lang, templates in
                            VStack(alignment: .leading, spacing: 12) {
                                HStack(spacing: 10) {
                                    LanguageIconBadge(language: lang, size: 32)
                                    Text(lang.rawValue)
                                        .font(.headline)
                                        .foregroundColor(.white)
                                }
                                .padding(.horizontal, 4)

                                ForEach(templates) { template in
                                    Button { onSelect(template) } label: {
                                        HStack(spacing: 14) {
                                            VStack(alignment: .leading, spacing: 6) {
                                                Text(template.name)
                                                    .font(.subheadline.weight(.semibold))
                                                    .foregroundColor(.white)
                                                Text(template.code)
                                                    .font(.system(size: 11, design: .monospaced))
                                                    .foregroundColor(.snippetString.opacity(0.8))
                                                    .lineLimit(2)
                                            }
                                            Spacer()
                                            Image(systemName: "arrow.down.circle.fill")
                                                .font(.title2)
                                                .foregroundColor(.snippetKeyword)
                                        }
                                        .padding(14)
                                        .ideCard(accent: lang.color, cornerRadius: 14, elevation: .list)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Templates")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(content: {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.snippetKeyword)
                }
            })
        }
    }
}
