//
//  LibraryFiltersSheet.swift
//  168SnippetSave
//

import SwiftUI

struct LibraryFiltersSheet: View {
    @ObservedObject var viewModel: SnippetSaveViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                IDEScreenBackground()

                ScrollView {
                    VStack(spacing: 16) {
                        InfoPanel(title: "Sort by", accent: .snippetKeyword) {
                            Picker("Sort", selection: $viewModel.sortOption) {
                                ForEach(SnippetSortOption.allCases) { option in
                                    Text(option.rawValue).tag(option)
                                }
                            }
                            .pickerStyle(.inline)
                            .labelsHidden()
                        }

                        InfoPanel(title: "Quick filters") {
                            FilterToggleCell(title: "Favorites only", icon: "star.fill", isOn: $viewModel.libraryFilters.favoritesOnly, color: .snippetString)
                            FilterToggleCell(title: "Modified in last 7 days", icon: "clock", isOn: $viewModel.libraryFilters.recentlyModifiedOnly, color: .snippetKeyword)
                        }

                        if !viewModel.allTags.isEmpty {
                            InfoPanel(title: "Tags (all required)") {
                                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                                    ForEach(viewModel.allTags, id: \.self) { tag in
                                        let selected = viewModel.libraryFilters.selectedTags.contains(tag)
                                        Button {
                                            if selected {
                                                viewModel.libraryFilters.selectedTags.removeAll { $0 == tag }
                                            } else {
                                                viewModel.libraryFilters.selectedTags.append(tag)
                                            }
                                        } label: {
                                            TagPill(text: tag, color: viewModel.metadata(for: tag).color)
                                                .opacity(selected ? 1 : 0.5)
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 20)
                                                        .stroke(selected ? viewModel.metadata(for: tag).color : Color.clear, lineWidth: 2)
                                                )
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Filters & Sort")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(content: {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Reset") { viewModel.resetFilters() }
                        .foregroundColor(.snippetKeyword)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        viewModel.saveAll()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(.snippetKeyword)
                }
            })
        }
    }
}

struct FilterToggleCell: View {
    let title: String
    let icon: String
    @Binding var isOn: Bool
    var color: Color = .snippetKeyword

    var body: some View {
        Toggle(isOn: $isOn) {
            Label(title, systemImage: icon)
                .foregroundColor(.white)
        }
        .tint(color)
        .padding(.vertical, 4)
    }
}
