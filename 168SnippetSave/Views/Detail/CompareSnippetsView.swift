//
//  CompareSnippetsView.swift
//  168SnippetSave
//

import SwiftUI

struct CompareSnippetsView: View {
    @ObservedObject var viewModel: SnippetSaveViewModel
    let primarySnippet: CodeSnippet
    @Environment(\.dismiss) private var dismiss

    @State private var secondaryId: UUID?

    private var secondary: CodeSnippet? {
        guard let id = secondaryId else { return nil }
        return viewModel.snippets.first(where: { $0.id == id })
    }

    private var diffLines: [DiffLine] {
        guard let secondary else { return [] }
        return CodeDiff.compare(left: primarySnippet.code, right: secondary.code)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.snippetBackground.ignoresSafeArea()
                VStack(alignment: .leading, spacing: 16) {
                    Picker("Compare with", selection: $secondaryId) {
                        Text("Select snippet").tag(nil as UUID?)
                        ForEach(viewModel.snippets.filter { $0.id != primarySnippet.id }) { s in
                            Text(s.title).tag(s.id as UUID?)
                        }
                    }
                    .pickerStyle(.menu)
                    .padding(.horizontal)

                    if secondary != nil {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 4) {
                                ForEach(diffLines) { line in
                                    diffRow(line)
                                }
                            }
                            .padding()
                        }
                    } else {
                        Text("Choose a second snippet to compare")
                            .foregroundColor(.gray)
                            .padding()
                    }
                }
            }
            .navigationTitle("Compare")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(content: {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.snippetKeyword)
                }
            })
        }
    }

    @ViewBuilder
    private func diffRow(_ line: DiffLine) -> some View {
        HStack(alignment: .top, spacing: 8) {
            if let num = line.lineNumber {
                Text("\(num)")
                    .font(.caption2)
                    .foregroundColor(.gray)
                    .frame(width: 24)
            }
            VStack(alignment: .leading, spacing: 2) {
                if let left = line.leftText {
                    Text(left)
                        .font(.system(.caption, design: .monospaced))
                        .foregroundColor(line.status == .removed ? .red.opacity(0.8) : .white)
                }
                if let right = line.rightText, line.status != .equal {
                    Text(right)
                        .font(.system(.caption, design: .monospaced))
                        .foregroundColor(line.status == .added ? .snippetString : .snippetKeyword)
                }
            }
        }
        .padding(.vertical, 2)
        .background(backgroundColor(for: line.status).opacity(0.15))
        .cornerRadius(4)
    }

    private func backgroundColor(for status: DiffStatus) -> Color {
        switch status {
        case .equal: return .clear
        case .changed: return .snippetKeyword
        case .added: return .snippetString
        case .removed: return .red
        }
    }
}
