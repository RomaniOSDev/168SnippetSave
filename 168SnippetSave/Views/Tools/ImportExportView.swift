//
//  ImportExportView.swift
//  168SnippetSave
//

import SwiftUI
import UniformTypeIdentifiers

struct ImportExportView: View {
    @ObservedObject var viewModel: SnippetSaveViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var showImporter = false
    @State private var showExporter = false
    @State private var exportDocument: JSONDocument?
    @State private var alertMessage: String?
    @State private var showAlert = false
    @State private var mergeOnImport = true

    var body: some View {
        NavigationStack {
            ZStack {
                Color.snippetBackground.ignoresSafeArea()
                List {
                    Section("Export") {
                        Button {
                            exportData()
                        } label: {
                            Label("Export JSON backup", systemImage: "square.and.arrow.up")
                        }
                        Text("Includes snippets, collections, and tag metadata.")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .listRowBackground(Color.snippetBackground.opacity(0.5))

                    Section("Import") {
                        Toggle("Merge with existing data", isOn: $mergeOnImport)
                            .tint(.snippetKeyword)
                        Button {
                            showImporter = true
                        } label: {
                            Label("Import JSON backup", systemImage: "square.and.arrow.down")
                        }
                    }
                    .listRowBackground(Color.snippetBackground.opacity(0.5))
                }
                .scrollContentBackground(.hidden)
                .foregroundColor(.white)
            }
            .navigationTitle("Backup")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(content: {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.snippetKeyword)
                }
            })
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: [.json],
                allowsMultipleSelection: false
            ) { result in
                handleImport(result)
            }
            .fileExporter(
                isPresented: $showExporter,
                document: exportDocument,
                contentType: .json,
                defaultFilename: "snippets-backup"
            ) { result in
                if case .failure(let error) = result {
                    alertMessage = error.localizedDescription
                    showAlert = true
                }
            }
            .alert("Backup", isPresented: $showAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(alertMessage ?? "")
            }
        }
    }

    private func exportData() {
        guard let data = viewModel.exportData() else {
            alertMessage = "Export failed"
            showAlert = true
            return
        }
        exportDocument = JSONDocument(data: data)
        showExporter = true
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            guard url.startAccessingSecurityScopedResource() else { return }
            defer { url.stopAccessingSecurityScopedResource() }
            if let data = try? Data(contentsOf: url) {
                let ok = viewModel.importData(from: data, merge: mergeOnImport)
                alertMessage = ok ? "Import successful" : "Invalid backup file"
                showAlert = true
            }
        case .failure(let error):
            alertMessage = error.localizedDescription
            showAlert = true
        }
    }
}

struct JSONDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data: Data

    init(data: Data) { self.data = data }
    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
