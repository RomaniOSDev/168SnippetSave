//
//  ContentView.swift
//  168SnippetSave
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = SnippetSaveViewModel()
    @State private var selectedTab = 0
    @State private var showOnboarding = !OnboardingStorage.hasCompleted

    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color.snippetCard)
        appearance.shadowColor = UIColor.black.withAlphaComponent(0.35)
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor(Color.snippetMuted)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor(Color.snippetMuted)]
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.snippetKeyword)
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(Color.snippetKeyword)]
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some View {
        ZStack {
            mainApp

            if showOnboarding {
                OnboardingView {
                    withAnimation(.easeInOut(duration: 0.35)) {
                        showOnboarding = false
                    }
                }
                .transition(.opacity)
                .zIndex(1)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: showOnboarding)
    }

    private var mainApp: some View {
        TabView(selection: $selectedTab) {
            HomeView(viewModel: viewModel, selectedTab: $selectedTab)
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(0)

            LibraryView(viewModel: viewModel)
                .tabItem { Label("Library", systemImage: "doc.text.fill") }
                .tag(1)

            FavoritesView(viewModel: viewModel)
                .tabItem { Label("Favorites", systemImage: "star.fill") }
                .tag(2)

            TagsView(viewModel: viewModel)
                .tabItem { Label("Tags", systemImage: "tag.fill") }
                .tag(3)

            StatsView(viewModel: viewModel)
                .tabItem { Label("Statistics", systemImage: "chart.bar.fill") }
                .tag(4)
        }
        .onAppear { viewModel.loadFromUserDefaults() }
        .tint(.snippetKeyword)
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
