//
//  VersionHistoryView.swift
//  168SnippetSave
//

import SwiftUI

struct VersionHistoryView: View {
    @ObservedObject var viewModel: SnippetSaveViewModel
    let snippet: CodeSnippet
    @Environment(\.dismiss) private var dismiss

    private var current: CodeSnippet {
        viewModel.snippets.first(where: { $0.id == snippet.id }) ?? snippet
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.snippetBackground.ignoresSafeArea()
                if current.versions.isEmpty {
                    Text("No saved versions yet. Versions are created when you edit a snippet.")
                        .foregroundColor(.gray)
                        .padding()
                } else {
                    List(current.versions) { version in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(version.title)
                                .font(.headline)
                                .foregroundColor(.white)
                            Text(formattedDate(version.savedAt))
                                .font(.caption)
                                .foregroundColor(.gray)
                            Text(version.code)
                                .font(.system(.caption, design: .monospaced))
                                .foregroundColor(.snippetString)
                                .lineLimit(3)
                        }
                        .listRowBackground(Color.snippetBackground.opacity(0.5))
                        .swipeActions {
                            Button("Restore") {
                                viewModel.restoreVersion(version, to: current.id)
                                dismiss()
                            }
                            .tint(.snippetKeyword)
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Version History")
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
