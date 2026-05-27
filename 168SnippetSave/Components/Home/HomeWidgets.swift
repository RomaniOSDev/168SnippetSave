//
//  HomeWidgets.swift
//  168SnippetSave
//

import SwiftUI
import Charts

// MARK: - Widget container

struct HomeWidgetCard<Content: View>: View {
    let title: String
    var subtitle: String?
    var accent: Color = .snippetKeyword
    var showArt: Bool = true
    @ViewBuilder var art: () -> AnyView
    @ViewBuilder let content: () -> Content

    init(
        title: String,
        subtitle: String? = nil,
        accent: Color = .snippetKeyword,
        showArt: Bool = false,
        art: @escaping () -> some View = { EmptyView() },
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.accent = accent
        self.showArt = showArt
        self.art = { AnyView(art()) }
        self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.white)
                    if let subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundColor(.snippetMuted)
                    }
                }
                Spacer()
                if showArt { art() }
            }
            content()
        }
        .padding(18)
        .ideCard(accent: accent, cornerRadius: 18, elevation: .raised)
    }
}

// MARK: - Mini stat widget

struct HomeMiniStatWidget: View {
    let title: String
    let value: String
    let art: WidgetArtStyle
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    art.view
                        .frame(width: 52, height: 52)
                    Spacer()
                }
                Text(value)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text(title)
                    .font(.caption.weight(.medium))
                    .foregroundColor(.snippetMuted)
            }
            .padding(16)
            .frame(width: 140, alignment: .leading)
            .ideCard(accent: color, cornerRadius: 16, elevation: .raised)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Quick action

struct HomeQuickAction: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let color: Color
    let tabIndex: Int?
    let action: (() -> Void)?
}

struct HomeQuickActionsWidget: View {
    let actions: [HomeQuickAction]
    var onAction: (HomeQuickAction) -> Void

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(actions) { item in
                Button { onAction(item) } label: {
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [item.color.opacity(0.35), item.color.opacity(0.08)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 52, height: 52)
                            Image(systemName: item.icon)
                                .font(.system(size: 22, weight: .semibold))
                                .foregroundColor(item.color)
                        }
                        Text(item.title)
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .ideCard(accent: item.color, cornerRadius: 16, elevation: .list)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Recent snippets widget

struct HomeRecentWidget: View {
    let snippets: [CodeSnippet]
    var collection: (UUID?) -> SnippetCollection?
    var onSelect: (CodeSnippet) -> Void
    var onSeeAll: () -> Void

    var body: some View {
        HomeWidgetCard(title: "Recently edited", subtitle: "Pick up where you left off", accent: .snippetKeyword) {
            if snippets.isEmpty {
                HStack(spacing: 16) {
                    EmptyLibraryIllustration()
                    Text("Create your first snippet to see it here")
                        .font(.caption)
                        .foregroundColor(.snippetMuted)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            } else {
                VStack(spacing: 10) {
                    ForEach(snippets) { snippet in
                        Button { onSelect(snippet) } label: {
                            SnippetListCell(
                                snippet: snippet,
                                collection: collection(snippet.collectionId)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    Button(action: onSeeAll) {
                        HStack {
                            Text("Open library")
                            Image(systemName: "arrow.right")
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.snippetKeyword)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                    }
                }
            }
        }
    }
}

// MARK: - Top copied widget

struct HomeTopCopiedWidget: View {
    let snippets: [CodeSnippet]
    var onSelect: (CodeSnippet) -> Void

    var body: some View {
        HomeWidgetCard(
            title: "Most copied",
            subtitle: "Your go-to snippets",
            accent: .snippetString,
            showArt: true,
            art: { WidgetArtStyle.copies.view }
        ) {
            if snippets.isEmpty {
                Text("Copy snippets to track usage")
                    .font(.caption)
                    .foregroundColor(.snippetMuted)
            } else {
                VStack(spacing: 8) {
                    ForEach(Array(snippets.prefix(3).enumerated()), id: \.element.id) { index, snippet in
                        Button { onSelect(snippet) } label: {
                            RankingCell(
                                rank: index + 1,
                                title: snippet.title,
                                subtitle: snippet.language.rawValue,
                                value: "\(snippet.usageCount)",
                                accent: index == 0 ? .snippetString : .snippetKeyword
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

// MARK: - Goals widget

struct HomeGoalsWidget: View {
    @ObservedObject var viewModel: SnippetSaveViewModel
    var onOpenStats: () -> Void

    var body: some View {
        HomeWidgetCard(
            title: "Your goals",
            subtitle: "\(Int(viewModel.snippetGoalProgress * 100))% snippet collection",
            accent: .snippetString,
            showArt: true,
            art: { WidgetArtStyle.goals.view }
        ) {
            VStack(spacing: 12) {
                GoalProgressCell(
                    title: "Snippets",
                    current: viewModel.totalSnippets,
                    target: viewModel.goals.targetSnippetCount,
                    progress: viewModel.snippetGoalProgress
                )
                GoalProgressCell(
                    title: "Languages",
                    current: viewModel.totalLanguages,
                    target: viewModel.goals.targetLanguageCount,
                    progress: viewModel.languageGoalProgress,
                    color: .snippetKeyword
                )
                Button(action: onOpenStats) {
                    HStack {
                        Text("View all statistics")
                        Spacer()
                        Image(systemName: "chart.bar.fill")
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.snippetString)
                }
            }
        }
    }
}

// MARK: - Activity chart widget

struct HomeActivityWidget: View {
    let activity: [SnippetSaveViewModel.WeeklyActivity]

    var body: some View {
        HomeWidgetCard(title: "Weekly activity", subtitle: "Snippets created", accent: .snippetKeyword) {
            Chart {
                ForEach(activity) { data in
                    BarMark(
                        x: .value("Day", data.day),
                        y: .value("Count", data.count)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.snippetKeyword, .snippetKeyword.opacity(0.4)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .cornerRadius(4)
                }
            }
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel().foregroundStyle(Color.snippetMuted)
                }
            }
            .chartYAxis {
                AxisMarks { _ in
                    AxisValueLabel().foregroundStyle(Color.snippetMuted)
                }
            }
            .frame(height: 120)
        }
    }
}

// MARK: - Collections widget

struct HomeCollectionsWidget: View {
    let collections: [SnippetCollection]
    var count: (UUID) -> Int
    var onSelect: (UUID?) -> Void

    var body: some View {
        HomeWidgetCard(
            title: "Folders",
            subtitle: "Organize by project",
            showArt: true,
            art: { WidgetArtStyle.folders.view }
        ) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    CollectionFolderCell(name: "All", icon: "square.grid.2x2", color: .snippetKeyword, count: nil, isSelected: false) {
                        onSelect(nil)
                    }
                    ForEach(collections) { collection in
                        CollectionFolderCell(
                            name: collection.name,
                            icon: collection.icon,
                            color: collection.color,
                            count: count(collection.id),
                            isSelected: false
                        ) {
                            onSelect(collection.id)
                        }
                    }
                }
            }
        }
    }
}

struct CollectionFolderCell: View {
    let name: String
    let icon: String
    let color: Color
    let count: Int?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [color.opacity(0.35), color.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 64, height: 56)
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(color)
                }
                Text(name)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                if let count {
                    Text("\(count)")
                        .font(.caption2)
                        .foregroundColor(.snippetMuted)
                }
            }
            .frame(width: 88)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected ? color.opacity(0.15) : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Languages widget

struct HomeLanguagesWidget: View {
    let stats: [SnippetSaveViewModel.LanguageStat]

    var body: some View {
        HomeWidgetCard(title: "Top languages", subtitle: "In your library") {
            if stats.isEmpty {
                HStack {
                    Image(systemName: "terminal")
                        .font(.largeTitle)
                        .foregroundColor(.snippetMuted)
                    Text("Add snippets to see language stats")
                        .font(.caption)
                        .foregroundColor(.snippetMuted)
                }
            } else {
                HStack(spacing: 16) {
                    LanguagesDonutArt(stats: stats)
                        .frame(width: 90, height: 90)
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(stats.prefix(4)) { stat in
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(stat.color)
                                    .frame(width: 8, height: 8)
                                Text(stat.name)
                                    .font(.caption)
                                    .foregroundColor(.white)
                                Spacer()
                                Text("\(stat.count)")
                                    .font(.caption.weight(.bold))
                                    .foregroundColor(stat.color)
                            }
                        }
                    }
                }
            }
        }
    }
}

struct LanguagesDonutArt: View {
    let stats: [SnippetSaveViewModel.LanguageStat]
    private var limited: [SnippetSaveViewModel.LanguageStat] { Array(stats.prefix(4)) }
    private var total: Int { max(limited.map(\.count).reduce(0, +), 1) }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.08), lineWidth: 12)
            ForEach(Array(limited.enumerated()), id: \.element.id) { index, stat in
                let preceding = limited.prefix(index).map(\.count).reduce(0, +)
                let start = Double(preceding) / Double(total)
                let slice = Double(stat.count) / Double(total)
                Circle()
                    .trim(from: start, to: start + slice)
                    .stroke(stat.color, style: StrokeStyle(lineWidth: 12, lineCap: .butt))
                    .rotationEffect(.degrees(-90))
            }
            Image(systemName: "chevron.left.forwardslash.chevron.right")
                .font(.caption)
                .foregroundColor(.snippetMuted)
        }
    }
}
