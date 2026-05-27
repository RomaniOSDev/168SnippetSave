//
//  TagEditorView.swift
//  168SnippetSave
//

import SwiftUI

struct TagEditorView: View {
    @ObservedObject var viewModel: SnippetSaveViewModel
    let tag: String
    @Environment(\.dismiss) private var dismiss

    @State private var category: TagCategory = .other
    @State private var colorHex: String = TagCategory.other.defaultColorHex

    var body: some View {
        NavigationStack {
            ZStack {
                Color.snippetBackground.ignoresSafeArea()
                Form {
                    Section {
                        Text("#\(tag)")
                            .font(.title2)
                            .foregroundColor(Color(hex: colorHex) ?? .snippetKeyword)
                    }
                    .listRowBackground(Color.snippetBackground.opacity(0.5))

                    Section("Category") {
                        Picker("Category", selection: $category) {
                            ForEach(TagCategory.allCases) { cat in
                                Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                            }
                        }
                        .onChange(of: category) { newValue in
                            colorHex = newValue.defaultColorHex
                        }
                    }
                    .listRowBackground(Color.snippetBackground.opacity(0.5))

                    Section("Preview") {
                        Text("#\(tag)")
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color(hex: colorHex)?.opacity(0.2) ?? Color.snippetKeyword.opacity(0.2))
                            .foregroundColor(Color(hex: colorHex) ?? .snippetKeyword)
                            .cornerRadius(12)
                    }
                    .listRowBackground(Color.snippetBackground.opacity(0.5))
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Edit Tag")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(content: {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.snippetKeyword)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        viewModel.setTagMetadata(tag, category: category, colorHex: colorHex)
                        dismiss()
                    }
                    .foregroundColor(.snippetKeyword)
                }
            })
            .onAppear {
                let meta = viewModel.metadata(for: tag)
                category = meta.category
                colorHex = meta.colorHex
            }
        }
    }
}
