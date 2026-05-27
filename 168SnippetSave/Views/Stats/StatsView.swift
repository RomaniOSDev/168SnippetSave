//
//  StatsView.swift
//  168SnippetSave
//

import SwiftUI
import Charts

struct StatsView: View {
    @ObservedObject var viewModel: SnippetSaveViewModel

    var body: some View {
        ZStack {
            IDEScreenBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    ScreenHeaderView(
                        title: "Statistics",
                        subtitle: "Your coding snippet insights"
                    )

                    overviewGrid
                    StreakHeroCell(days: viewModel.currentStreak)
                        .padding(.horizontal, 20)
                    goalsPanel
                    topCopiedPanel
                    languagePanel
                    activityPanel
                }
                .padding(.bottom, 32)
            }
        }
    }

    private var overviewGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatMetricCell(title: "Snippets", value: "\(viewModel.totalSnippets)", icon: "doc.text.fill", color: .snippetKeyword)
            StatMetricCell(title: "Languages", value: "\(viewModel.totalLanguages)", icon: "terminal.fill", color: .snippetKeyword)
            StatMetricCell(title: "Tags", value: "\(viewModel.totalTags)", icon: "tag.fill", color: .snippetKeyword)
            StatMetricCell(title: "Copies", value: "\(viewModel.totalCopies)", icon: "doc.on.doc.fill", color: .snippetString)
        }
        .padding(.horizontal, 20)
    }

    private var goalsPanel: some View {
        InfoPanel(title: "Goals", accent: .snippetString) {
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
            GoalProgressCell(
                title: "Tags",
                current: viewModel.totalTags,
                target: viewModel.goals.targetTagCount,
                progress: viewModel.tagGoalProgress
            )

            Divider().background(Color.snippetBorder)

            Stepper("Snippet goal: \(viewModel.goals.targetSnippetCount)", value: $viewModel.goals.targetSnippetCount, in: 5...500, step: 5)
                .onChange(of: viewModel.goals.targetSnippetCount) { _ in viewModel.saveAll() }
            Stepper("Language goal: \(viewModel.goals.targetLanguageCount)", value: $viewModel.goals.targetLanguageCount, in: 1...20)
                .onChange(of: viewModel.goals.targetLanguageCount) { _ in viewModel.saveAll() }
            Stepper("Tag goal: \(viewModel.goals.targetTagCount)", value: $viewModel.goals.targetTagCount, in: 5...100, step: 5)
                .onChange(of: viewModel.goals.targetTagCount) { _ in viewModel.saveAll() }
        }
        .padding(.horizontal, 20)
        .foregroundColor(.white)
    }

    private var topCopiedPanel: some View {
        InfoPanel(title: "Most copied", accent: .snippetString) {
            if viewModel.topCopiedSnippets.isEmpty {
                Text("No copies yet")
                    .foregroundColor(.snippetMuted)
            } else {
                ForEach(Array(viewModel.topCopiedSnippets.enumerated()), id: \.element.id) { index, snippet in
                    RankingCell(
                        rank: index + 1,
                        title: snippet.title,
                        subtitle: snippet.language.rawValue,
                        value: "\(snippet.usageCount)",
                        accent: index == 0 ? .snippetString : .snippetKeyword
                    )
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private var languagePanel: some View {
        InfoPanel(title: "Popular languages") {
            if viewModel.languageStats.isEmpty {
                Text("No data yet").foregroundColor(.snippetMuted)
            } else {
                ForEach(viewModel.languageStats) { stat in
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(stat.color.opacity(0.18))
                                .frame(width: 36, height: 36)
                            Image(systemName: stat.icon)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(stat.color)
                        }
                        Text(stat.name)
                            .foregroundColor(.white)
                        Spacer()
                        Text("\(stat.count)")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.snippetKeyword)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private var activityPanel: some View {
        InfoPanel(title: "Created by day") {
            Chart {
                ForEach(viewModel.weeklyActivity) { data in
                    BarMark(
                        x: .value("Day", data.day),
                        y: .value("Snippets", data.count)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.snippetKeyword, .snippetKeyword.opacity(0.5)],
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
                    AxisGridLine().foregroundStyle(Color.snippetBorder)
                    AxisValueLabel().foregroundStyle(Color.snippetMuted)
                }
            }
            .frame(height: 160)
        }
        .padding(.horizontal, 20)
    }
}
