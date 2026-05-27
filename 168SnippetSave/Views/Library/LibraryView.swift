//
//  LibraryView.swift
//  168SnippetSave
//

import SwiftUI

struct LibraryView: View {
    @ObservedObject var viewModel: SnippetSaveViewModel
    @State private var showAddSheet = false
    @State private var showFilters = false
    @State private var showCollections = false
    @State private var showImportExport = false
    @State private var showSearchHistory = false
    @State private var isGridLayout = true
    @State private var selectedSnippet: CodeSnippet?
    @State private var compareSnippet: CodeSnippet?

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                IDEScreenBackground()

                ScrollView {
                    VStack(spacing: 18) {
                        headerSection
                        if viewModel.activeFiltersCount > 0 {
                            ActiveFilterBanner(count: viewModel.activeFiltersCount) {
                                viewModel.resetFilters()
                            }
                        }
                        quickAccessSection
                        statsSection
                        searchSection
                        filtersSection
                        snippetsContent
                    }
                    .padding(.bottom, 120)
                }

                VStack(spacing: 10) {
                    if viewModel.showUndoBanner {
                        UndoDeleteBanner { viewModel.undoDelete() }
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    HStack {
                        Spacer()
                        IDEFloatingButton { showAddSheet = true }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 12)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showAddSheet) { AddSnippetView(viewModel: viewModel) }
            .sheet(isPresented: $showFilters) { LibraryFiltersSheet(viewModel: viewModel) }
            .sheet(isPresented: $showCollections) { ManageCollectionsView(viewModel: viewModel) }
            .sheet(isPresented: $showImportExport) { ImportExportView(viewModel: viewModel) }
            .sheet(item: $compareSnippet) { snippet in
                CompareSnippetsView(viewModel: viewModel, primarySnippet: snippet)
            }
            .navigationDestination(item: $selectedSnippet) { snippet in
                SnippetDetailView(viewModel: viewModel, snippet: snippet)
            }
        }
    }

    private var headerSection: some View {
        ScreenHeaderView(
            title: "Library",
            subtitle: "\(viewModel.filteredSnippets.count) of \(viewModel.totalSnippets) snippets"
        ) {
            HStack(spacing: 8) {
                LayoutToggleCell(isGrid: $isGridLayout)
                IconToolbarButton(icon: "line.3.horizontal.decrease.circle", action: { showFilters = true }, badge: viewModel.activeFiltersCount)
                IconToolbarButton(icon: "folder.fill", action: { showCollections = true })
                IconToolbarButton(icon: "arrow.up.arrow.down.circle", action: { showImportExport = true })
            }
        }
    }

    @ViewBuilder
    private var quickAccessSection: some View {
        if !viewModel.topCopiedSnippets.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeaderView(title: "Most copied")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(Array(viewModel.topCopiedSnippets.enumerated()), id: \.element.id) { index, snippet in
                            Button { selectedSnippet = snippet } label: {
                                QuickAccessCell(snippet: snippet, rank: index + 1)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
    }

    private var statsSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                StatMetricCell(title: "Snippets", value: "\(viewModel.totalSnippets)", icon: "doc.text.fill", color: .snippetKeyword, compact: true)
                    .frame(width: 128)
                StatMetricCell(title: "Languages", value: "\(viewModel.totalLanguages)", icon: "terminal.fill", color: .snippetKeyword, compact: true)
                    .frame(width: 128)
                StatMetricCell(title: "Favorites", value: "\(viewModel.favoriteCount)", icon: "star.fill", color: .snippetString, compact: true)
                    .frame(width: 128)
                StatMetricCell(title: "Streak", value: "\(viewModel.currentStreak)d", icon: "flame.fill", color: .snippetString, compact: true)
                    .frame(width: 128)
            }
            .padding(.horizontal, 20)
        }
    }

    private var searchSection: some View {
        IDESearchBar(
            text: $viewModel.searchText,
            showHistory: !viewModel.searchHistory.isEmpty,
            onHistoryTap: { showSearchHistory.toggle() },
            onSubmit: { viewModel.commitSearch() }
        ) {
            if showSearchHistory {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(viewModel.searchHistory, id: \.self) { item in
                            HistoryChipCell(title: item) { viewModel.searchText = item }
                        }
                        Button("Clear") { viewModel.clearSearchHistory() }
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.snippetMuted)
                    }
                }
            }
        }
    }

    private var filtersSection: some View {
        VStack(spacing: 12) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterChipCell(title: "All folders", isSelected: viewModel.selectedCollectionId == nil, color: .snippetKeyword, icon: "folder") {
                        viewModel.selectedCollectionId = nil
                    }
                    ForEach(viewModel.collections) { collection in
                        FilterChipCell(
                            title: collection.name,
                            isSelected: viewModel.selectedCollectionId == collection.id,
                            color: collection.color,
                            icon: collection.icon
                        ) {
                            viewModel.selectedCollectionId = collection.id
                        }
                    }
                }
                .padding(.horizontal, 20)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterChipCell(title: "All langs", isSelected: viewModel.selectedLanguage == nil, color: .snippetKeyword) {
                        viewModel.selectedLanguage = nil
                    }
                    ForEach(ProgrammingLanguage.allCases, id: \.self) { language in
                        FilterChipCell(
                            title: language.rawValue,
                            isSelected: viewModel.selectedLanguage == language,
                            color: language.color,
                            icon: language.icon
                        ) {
                            viewModel.selectedLanguage = language
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    @ViewBuilder
    private var snippetsContent: some View {
        if viewModel.filteredSnippets.isEmpty {
            EmptyStateView(
                icon: "doc.text.magnifyingglass",
                title: "No snippets found",
                message: "Try changing filters or create a new snippet",
                buttonTitle: "New snippet"
            ) {
                showAddSheet = true
            }
            .padding(.top, 24)
        } else if isGridLayout {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                ForEach(viewModel.filteredSnippets) { snippet in
                    snippetCell(snippet)
                }
            }
            .padding(.horizontal, 20)
        } else {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.filteredSnippets) { snippet in
                    snippetCell(snippet)
                }
            }
            .padding(.horizontal, 20)
        }
    }

    @ViewBuilder
    private func snippetCell(_ snippet: CodeSnippet) -> some View {
        let tagColors = Dictionary(uniqueKeysWithValues: snippet.tags.map { ($0, viewModel.metadata(for: $0).color) })
        Group {
            if isGridLayout {
                SnippetGridCell(
                    snippet: snippet,
                    collection: viewModel.collection(for: snippet.collectionId),
                    tagColors: tagColors
                )
            } else {
                SnippetListCell(
                    snippet: snippet,
                    collection: viewModel.collection(for: snippet.collectionId)
                )
            }
        }
        .onTapGesture { selectedSnippet = snippet }
        .contextMenu { snippetContextMenu(snippet) }
    }

    @ViewBuilder
    private func snippetContextMenu(_ snippet: CodeSnippet) -> some View {
        Button { viewModel.copyToClipboard(snippet.code, from: snippet) } label: {
            Label("Copy", systemImage: "doc.on.doc")
        }
        Button { viewModel.duplicateSnippet(snippet) } label: {
            Label("Duplicate", systemImage: "plus.square.on.square")
        }
        Button { compareSnippet = snippet } label: {
            Label("Compare", systemImage: "arrow.left.arrow.right")
        }
        Button { viewModel.toggleFavorite(snippet) } label: {
            Label(snippet.isFavorite ? "Unfavorite" : "Favorite", systemImage: "star")
        }
        Button(role: .destructive) { viewModel.deleteSnippet(snippet) } label: {
            Label("Delete", systemImage: "trash")
        }
    }
}
