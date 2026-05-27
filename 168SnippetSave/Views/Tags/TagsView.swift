//
//  TagsView.swift
//  168SnippetSave
//

import SwiftUI

struct TagsView: View {
    @ObservedObject var viewModel: SnippetSaveViewModel
    @State private var selectedTag: String?
    @State private var selectedSnippet: CodeSnippet?
    @State private var editingTag: String?

    var body: some View {
        NavigationStack {
            ZStack {
                IDEScreenBackground()

                ScrollView {
                    VStack(spacing: 20) {
                        ScreenHeaderView(
                            title: "Tags",
                            subtitle: "\(viewModel.allTags.count) labels across snippets"
                        )

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(TagCategory.allCases) { category in
                                    CategoryLegendCell(category: category)
                                }
                            }
                            .padding(.horizontal, 20)
                        }

                        if viewModel.allTags.isEmpty {
                            EmptyStateView(
                                icon: "tag",
                                title: "No tags yet",
                                message: "Add comma-separated tags when creating snippets"
                            )
                            .padding(.top, 40)
                        } else {
                            LazyVGrid(
                                columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
                                spacing: 12
                            ) {
                                ForEach(viewModel.allTags, id: \.self) { tag in
                                    let meta = viewModel.metadata(for: tag)
                                    TagGridCell(
                                        tag: tag,
                                        count: viewModel.tagCount(tag),
                                        isSelected: selectedTag == tag,
                                        color: meta.color,
                                        category: meta.category.rawValue
                                    )
                                    .onTapGesture { selectedTag = selectedTag == tag ? nil : tag }
                                    .onLongPressGesture { editingTag = tag }
                                }
                            }
                            .padding(.horizontal, 20)

                            Text("Tap to filter • Long press to edit")
                                .font(.caption)
                                .foregroundColor(.snippetMuted)
                                .frame(maxWidth: .infinity)
                        }

                        if let selectedTag {
                            VStack(alignment: .leading, spacing: 14) {
                                SectionHeaderView(title: "Tagged #\(selectedTag)")
                                LazyVStack(spacing: 12) {
                                    ForEach(viewModel.snippetsByTag(selectedTag)) { snippet in
                                        SnippetListCell(
                                            snippet: snippet,
                                            tagColor: viewModel.metadata(for: selectedTag).color,
                                            style: .tagged
                                        )
                                        .onTapGesture { selectedSnippet = snippet }
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                    }
                    .padding(.bottom, 32)
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(item: $selectedSnippet) { snippet in
                SnippetDetailView(viewModel: viewModel, snippet: snippet)
            }
            .sheet(isPresented: Binding(
                get: { editingTag != nil },
                set: { if !$0 { editingTag = nil } }
            )) {
                if let tag = editingTag {
                    TagEditorView(viewModel: viewModel, tag: tag)
                }
            }
        }
    }
}
