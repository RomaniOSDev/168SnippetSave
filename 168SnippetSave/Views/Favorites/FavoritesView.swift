//
//  FavoritesView.swift
//  168SnippetSave
//

import SwiftUI

struct FavoritesView: View {
    @ObservedObject var viewModel: SnippetSaveViewModel
    @State private var selectedSnippet: CodeSnippet?

    var body: some View {
        NavigationStack {
            ZStack {
                IDEScreenBackground()

                ScrollView {
                    VStack(spacing: 18) {
                        ScreenHeaderView(
                            title: "Favorites",
                            subtitle: "\(viewModel.favoriteSnippets.count) starred snippets",
                            accent: .snippetString
                        )

                        if viewModel.favoriteSnippets.isEmpty {
                            EmptyStateView(
                                icon: "star",
                                title: "No favorites yet",
                                message: "Star snippets from the library or detail screen"
                            )
                            .padding(.top, 60)
                        } else {
                            LazyVStack(spacing: 12) {
                                ForEach(viewModel.favoriteSnippets) { snippet in
                                    SnippetListCell(
                                        snippet: snippet,
                                        collection: viewModel.collection(for: snippet.collectionId),
                                        style: .favorite
                                    )
                                    .onTapGesture { selectedSnippet = snippet }
                                    .contextMenu {
                                        Button { viewModel.copyToClipboard(snippet.code, from: snippet) } label: {
                                            Label("Copy", systemImage: "doc.on.doc")
                                        }
                                        Button { viewModel.toggleFavorite(snippet) } label: {
                                            Label("Remove", systemImage: "star.slash")
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                    .padding(.bottom, 32)
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(item: $selectedSnippet) { snippet in
                SnippetDetailView(viewModel: viewModel, snippet: snippet)
            }
        }
    }
}
