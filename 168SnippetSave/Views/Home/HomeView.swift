//
//  HomeView.swift
//  168SnippetSave
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: SnippetSaveViewModel
    @Binding var selectedTab: Int

    @State private var showAddSheet = false
    @State private var showSettings = false
    @State private var selectedSnippet: CodeSnippet?

    private var quickActions: [HomeQuickAction] {
        [
            HomeQuickAction(title: "New snippet", icon: "plus.circle.fill", color: .snippetKeyword, tabIndex: nil, action: nil),
            HomeQuickAction(title: "Library", icon: "books.vertical.fill", color: .snippetKeyword, tabIndex: 1, action: nil),
            HomeQuickAction(title: "Favorites", icon: "star.fill", color: .snippetString, tabIndex: 2, action: nil),
            HomeQuickAction(title: "Statistics", icon: "chart.bar.fill", color: .snippetString, tabIndex: 4, action: nil)
        ]
    }

    var body: some View {
        NavigationStack {
            ZStack {
                IDEScreenBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 22) {
                        topBar
                        heroSection
                        miniStatsRow
                        quickActionsSection
                        recentSection
                        twoColumnWidgets
                        collectionsSection
                        activitySection
                    }
                    .padding(.bottom, 28)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showAddSheet) {
                AddSnippetView(viewModel: viewModel)
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .navigationDestination(item: $selectedSnippet) { snippet in
                SnippetDetailView(viewModel: viewModel, snippet: snippet)
            }
        }
    }

    private var topBar: some View {
        HStack {
            Spacer()
            IconToolbarButton(icon: "gearshape.fill", action: { showSettings = true })
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Hero

    private var heroSection: some View {
        HStack(alignment: .center, spacing: 0) {
            VStack(alignment: .leading, spacing: 12) {
                Text(viewModel.greeting)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.snippetString)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(Color.snippetString.opacity(0.15)))

                Text("Your code\nworkspace")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .lineSpacing(2)

                HStack(spacing: 16) {
                    Label("\(viewModel.totalSnippets) snippets", systemImage: "doc.text.fill")
                    if viewModel.currentStreak > 0 {
                        Label("\(viewModel.currentStreak)d streak", systemImage: "flame.fill")
                            .foregroundColor(.snippetString)
                    }
                }
                .font(.caption)
                .foregroundColor(.snippetMuted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            HomeHeroIllustration()
                .frame(width: 200)
                .drawingGroup(opaque: false)
        }
        .padding(20)
        .ideCard(accent: .snippetKeyword, cornerRadius: 22, elevation: .hero)
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    // MARK: - Mini stats

    private var miniStatsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                HomeMiniStatWidget(
                    title: "Snippets",
                    value: "\(viewModel.totalSnippets)",
                    art: .snippets,
                    color: .snippetKeyword
                ) { selectedTab = 1 }

                HomeMiniStatWidget(
                    title: "Favorites",
                    value: "\(viewModel.favoriteCount)",
                    art: .favorites,
                    color: .snippetString
                ) { selectedTab = 2 }

                HomeMiniStatWidget(
                    title: "Streak",
                    value: "\(viewModel.currentStreak)d",
                    art: .streak,
                    color: .snippetString
                ) { selectedTab = 4 }

                HomeMiniStatWidget(
                    title: "Copies",
                    value: "\(viewModel.totalCopies)",
                    art: .copies,
                    color: .snippetKeyword
                ) { selectedTab = 4 }

                HomeMiniStatWidget(
                    title: "This week",
                    value: "\(viewModel.modifiedThisWeekCount)",
                    art: .tags,
                    color: .snippetKeyword
                ) { selectedTab = 1 }
            }
            .padding(.horizontal, 20)
        }
    }

    // MARK: - Quick actions

    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderView(title: "Quick actions")
            HomeQuickActionsWidget(actions: quickActions) { action in
                if action.title == "New snippet" {
                    showAddSheet = true
                } else if let tab = action.tabIndex {
                    selectedTab = tab
                }
            }
            .padding(.horizontal, 20)
        }
    }

    // MARK: - Recent

    private var recentSection: some View {
        HomeRecentWidget(
            snippets: viewModel.recentSnippets,
            collection: { viewModel.collection(for: $0) },
            onSelect: { selectedSnippet = $0 },
            onSeeAll: { selectedTab = 1 }
        )
        .padding(.horizontal, 20)
    }

    // MARK: - Two column

    private var twoColumnWidgets: some View {
        VStack(spacing: 14) {
            HomeTopCopiedWidget(snippets: viewModel.topCopiedSnippets) { selectedSnippet = $0 }
            HomeGoalsWidget(viewModel: viewModel) { selectedTab = 4 }
            HomeLanguagesWidget(stats: viewModel.languageStats)
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Collections

    private var collectionsSection: some View {
        HomeCollectionsWidget(
            collections: viewModel.collections,
            count: { viewModel.snippetCount(in: $0) },
            onSelect: { id in
                viewModel.selectedCollectionId = id
                selectedTab = 1
            }
        )
        .padding(.horizontal, 20)
    }

    // MARK: - Activity

    private var activitySection: some View {
        HomeActivityWidget(activity: viewModel.weeklyActivity)
            .padding(.horizontal, 20)
    }
}
