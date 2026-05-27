//
//  ManageCollectionsView.swift
//  168SnippetSave
//

import SwiftUI

struct ManageCollectionsView: View {
    @ObservedObject var viewModel: SnippetSaveViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var newName = ""

    var body: some View {
        NavigationStack {
            ZStack {
                IDEScreenBackground()

                ScrollView {
                    VStack(spacing: 14) {
                        ForEach(viewModel.collections) { collection in
                            HStack(spacing: 14) {
                                ZStack {
                                    Circle()
                                        .fill(collection.color.opacity(0.2))
                                        .frame(width: 44, height: 44)
                                    Image(systemName: collection.icon)
                                        .foregroundColor(collection.color)
                                }
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(collection.name)
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    Text("\(viewModel.snippetCount(in: collection.id)) snippets")
                                        .font(.caption)
                                        .foregroundColor(.snippetMuted)
                                }
                                Spacer()
                            }
                            .padding(16)
                            .ideCard(accent: collection.color, cornerRadius: 14, elevation: .list)
                            .contextMenu {
                                Button(role: .destructive) {
                                    viewModel.deleteCollection(collection)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }

                        InfoPanel(title: "New collection") {
                            TextField("Folder name", text: $newName)
                                .foregroundColor(.white)
                                .padding(12)
                                .background(RoundedRectangle(cornerRadius: 10).fill(Color.black.opacity(0.2)))

                            Button("Add folder") {
                                let name = newName.trimmingCharacters(in: .whitespaces)
                                guard !name.isEmpty else { return }
                                viewModel.addCollection(name: name)
                                newName = ""
                            }
                            .buttonStyle(PrimaryButtonStyle())
                            .disabled(newName.trimmingCharacters(in: .whitespaces).isEmpty)
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Collections")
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
