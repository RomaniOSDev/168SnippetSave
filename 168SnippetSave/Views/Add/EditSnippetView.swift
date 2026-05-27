//
//  EditSnippetView.swift
//  168SnippetSave
//

import SwiftUI

struct EditSnippetView: View {
    @ObservedObject var viewModel: SnippetSaveViewModel
    let snippet: CodeSnippet
    @Environment(\.dismiss) private var dismiss

    @State private var title: String
    @State private var code: String
    @State private var language: ProgrammingLanguage
    @State private var tagsString: String
    @State private var description: String
    @State private var isFavorite: Bool
    @State private var collectionId: UUID?

    init(viewModel: SnippetSaveViewModel, snippet: CodeSnippet) {
        self.viewModel = viewModel
        self.snippet = snippet
        _title = State(initialValue: snippet.title)
        _code = State(initialValue: snippet.code)
        _language = State(initialValue: snippet.language)
        _tagsString = State(initialValue: snippet.tags.joined(separator: ", "))
        _description = State(initialValue: snippet.description)
        _isFavorite = State(initialValue: snippet.isFavorite)
        _collectionId = State(initialValue: snippet.collectionId)
    }

    private var parsedTags: [String] {
        tagsString
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    private var suggestions: [String] {
        viewModel.suggestedTags(title: title, language: language, code: code, existing: parsedTags)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.snippetBackground.ignoresSafeArea()
                snippetForm
            }
            .navigationTitle("Edit Snippet")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar(content: {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.snippetKeyword)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveChanges() }
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.snippetKeyword)
                        .cornerRadius(8)
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            })
        }
        .presentationDetents([.large])
    }

    private var snippetForm: some View {
        Form {
            Section {
                TextField("Title", text: $title)
                    .foregroundColor(.white)
                    .listRowBackground(Color.snippetBackground.opacity(0.5))

                Picker("Language", selection: $language) {
                    ForEach(ProgrammingLanguage.allCases, id: \.self) { lang in
                        Text(lang.rawValue).tag(lang)
                    }
                }
                .listRowBackground(Color.snippetBackground.opacity(0.5))

                Picker("Collection", selection: $collectionId) {
                    Text("None").tag(nil as UUID?)
                    ForEach(viewModel.collections) { collection in
                        Text(collection.name).tag(collection.id as UUID?)
                    }
                }
                .listRowBackground(Color.snippetBackground.opacity(0.5))
            }

            Section(header: Text("Code").foregroundColor(.gray)) {
                TextEditor(text: $code)
                    .frame(height: 200)
                    .font(.system(.body, design: .monospaced))
                    .foregroundColor(.white)
                    .scrollContentBackground(.hidden)
                    .listRowBackground(Color.snippetBackground.opacity(0.5))
            }

            Section(header: Text("Tags").foregroundColor(.gray)) {
                TextField("Tags separated by commas", text: $tagsString)
                    .foregroundColor(.white)
                    .listRowBackground(Color.snippetBackground.opacity(0.5))

                SuggestedTagsView(suggestions: suggestions) { tag in
                    if tagsString.isEmpty {
                        tagsString = tag
                    } else {
                        tagsString += ", \(tag)"
                    }
                }
                .listRowBackground(Color.snippetBackground.opacity(0.5))
            }

            Section(header: Text("Description").foregroundColor(.gray)) {
                TextEditor(text: $description)
                    .frame(height: 80)
                    .foregroundColor(.white)
                    .scrollContentBackground(.hidden)
                    .listRowBackground(Color.snippetBackground.opacity(0.5))
            }

            Section {
                Toggle("Favorite", isOn: $isFavorite)
                    .tint(.snippetString)
                    .listRowBackground(Color.snippetBackground.opacity(0.5))
            }
        }
        .scrollContentBackground(.hidden)
        .foregroundColor(.white)
        .accentColor(.snippetKeyword)
    }

    private func saveChanges() {
        var updated = snippet
        updated.title = title.trimmingCharacters(in: .whitespaces)
        updated.code = code
        updated.language = language
        updated.tags = parsedTags
        updated.description = description
        updated.isFavorite = isFavorite
        updated.collectionId = collectionId
        for tag in parsedTags where viewModel.tagMetadata[tag] == nil {
            viewModel.setTagMetadata(tag, category: .other)
        }
        viewModel.updateSnippet(updated, saveVersion: true)
        dismiss()
    }
}
