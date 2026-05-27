//
//  LineNotesEditorView.swift
//  168SnippetSave
//

import SwiftUI

struct LineNotesEditorView: View {
    @ObservedObject var viewModel: SnippetSaveViewModel
    let snippet: CodeSnippet
    @Environment(\.dismiss) private var dismiss

    @State private var selectedLine = 1
    @State private var noteText = ""

    private var current: CodeSnippet {
        viewModel.snippets.first(where: { $0.id == snippet.id }) ?? snippet
    }

    private var lineCount: Int {
        max(1, current.code.components(separatedBy: .newlines).count)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.snippetBackground.ignoresSafeArea()
                Form {
                    Section("Line") {
                        Stepper("Line \(selectedLine)", value: $selectedLine, in: 1...lineCount)
                            .onChange(of: selectedLine) { _ in loadNoteForLine() }
                    }
                    .listRowBackground(Color.snippetBackground.opacity(0.5))

                    Section("Note") {
                        TextEditor(text: $noteText)
                            .frame(height: 100)
                            .foregroundColor(.white)
                            .scrollContentBackground(.hidden)
                    }
                    .listRowBackground(Color.snippetBackground.opacity(0.5))

                    if !current.lineNotes.isEmpty {
                        Section("Existing notes") {
                            ForEach(current.lineNotes) { lineNote in
                                Button {
                                    selectedLine = lineNote.lineNumber
                                    noteText = lineNote.note
                                } label: {
                                    HStack {
                                        Text("Line \(lineNote.lineNumber)")
                                            .foregroundColor(.snippetKeyword)
                                        Text(lineNote.note)
                                            .foregroundColor(.gray)
                                            .lineLimit(1)
                                    }
                                }
                            }
                        }
                        .listRowBackground(Color.snippetBackground.opacity(0.5))
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Line Notes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(content: {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.snippetKeyword)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        viewModel.setLineNote(snippetId: current.id, lineNumber: selectedLine, note: noteText)
                        dismiss()
                    }
                    .foregroundColor(.snippetKeyword)
                }
            })
            .onAppear { loadNoteForLine() }
        }
    }

    private func loadNoteForLine() {
        noteText = current.lineNotes.first(where: { $0.lineNumber == selectedLine })?.note ?? ""
    }
}
