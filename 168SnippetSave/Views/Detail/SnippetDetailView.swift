//
//  SnippetDetailView.swift
//  168SnippetSave
//

import SwiftUI

struct SnippetDetailView: View {
    @ObservedObject var viewModel: SnippetSaveViewModel
    let snippet: CodeSnippet

    @Environment(\.dismiss) private var dismiss
    @State private var showEditSheet = false
    @State private var showDeleteConfirmation = false
    @State private var showVersions = false
    @State private var showLineNotes = false
    @State private var showCompare = false
    @State private var showShare = false
    @State private var navigateToRelated: CodeSnippet?

    private var currentSnippet: CodeSnippet {
        viewModel.snippets.first(where: { $0.id == snippet.id }) ?? snippet
    }

    var body: some View {
        ZStack {
            IDEScreenBackground()

            ScrollView {
                VStack(spacing: 18) {
                    headerBlock
                    codeBlock
                    descriptionBlock
                    tagsBlock
                    relatedBlock
                    toolsGrid
                    actionButtons
                }
                .padding(.bottom, 28)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar(content: {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button { showShare = true } label: { Label("Share", systemImage: "square.and.arrow.up") }
                    Button { viewModel.duplicateSnippet(currentSnippet) } label: { Label("Duplicate", systemImage: "plus.square.on.square") }
                    Button { showCompare = true } label: { Label("Compare", systemImage: "arrow.left.arrow.right") }
                    Button { viewModel.toggleFavorite(currentSnippet) } label: {
                        Label(currentSnippet.isFavorite ? "Unfavorite" : "Favorite", systemImage: "star")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle.fill")
                        .font(.title2)
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(Color.snippetKeyword, Color.snippetBackground)
                }
            }
        })
        .sheet(isPresented: $showEditSheet) { EditSnippetView(viewModel: viewModel, snippet: currentSnippet) }
        .sheet(isPresented: $showVersions) { VersionHistoryView(viewModel: viewModel, snippet: currentSnippet) }
        .sheet(isPresented: $showLineNotes) { LineNotesEditorView(viewModel: viewModel, snippet: currentSnippet) }
        .sheet(isPresented: $showCompare) { CompareSnippetsView(viewModel: viewModel, primarySnippet: currentSnippet) }
        .sheet(isPresented: $showShare) { ShareSnippetView(snippet: currentSnippet, shareText: viewModel.shareText(for: currentSnippet)) }
        .navigationDestination(item: $navigateToRelated) { related in
            SnippetDetailView(viewModel: viewModel, snippet: related)
        }
        .alert("Delete Snippet?", isPresented: $showDeleteConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                viewModel.deleteSnippet(currentSnippet)
                dismiss()
            }
        } message: {
            Text("You can undo within 5 seconds from the Library.")
        }
    }

    private var headerBlock: some View {
        HStack(alignment: .top, spacing: 16) {
            LanguageIconBadge(language: currentSnippet.language, size: 64)

            VStack(alignment: .leading, spacing: 8) {
                Text(currentSnippet.title)
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Text(currentSnippet.language.rawValue)
                    .font(.subheadline)
                    .foregroundColor(.snippetMuted)

                if let collection = viewModel.collection(for: currentSnippet.collectionId) {
                    HStack(spacing: 6) {
                        Image(systemName: collection.icon)
                        Text(collection.name)
                    }
                    .font(.caption.weight(.medium))
                    .foregroundColor(collection.color)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(collection.color.opacity(0.15)))
                }

                HStack(spacing: 16) {
                    Label(formattedDate(currentSnippet.creationDate), systemImage: "calendar")
                    UsageBadge(count: currentSnippet.usageCount)
                }
                .font(.caption)
                .foregroundColor(.snippetMuted)
            }

            if currentSnippet.isFavorite {
                Image(systemName: "star.fill")
                    .font(.title2)
                    .foregroundColor(.snippetString)
                    .padding(10)
                    .background(Circle().fill(Color.snippetString.opacity(0.15)))
            }
        }
        .padding(20)
        .ideCard(accent: currentSnippet.language.color, cornerRadius: 18, elevation: .hero)
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private var codeBlock: some View {
        InfoPanel(title: "Code", accent: .snippetKeyword) {
            ScrollView(.horizontal, showsIndicators: true) {
                CodeBlockView(
                    code: currentSnippet.code,
                    language: currentSnippet.language,
                    lineNotes: currentSnippet.lineNotes
                )
            }

            Button {
                viewModel.copyToClipboard(currentSnippet.code, from: currentSnippet)
            } label: {
                Label("Copy to clipboard", systemImage: "doc.on.doc")
            }
            .buttonStyle(PrimaryButtonStyle())
        }
        .padding(.horizontal, 20)
    }

    @ViewBuilder
    private var descriptionBlock: some View {
        if !currentSnippet.description.isEmpty {
            InfoPanel(title: "Description") {
                Text(currentSnippet.description)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.9))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 20)
        }
    }

    @ViewBuilder
    private var tagsBlock: some View {
        if !currentSnippet.tags.isEmpty {
            InfoPanel(title: "Tags", accent: .snippetKeyword) {
                FlowLayout(spacing: 8) {
                    ForEach(currentSnippet.tags, id: \.self) { tag in
                        TagPill(text: tag, color: viewModel.metadata(for: tag).color)
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }

    @ViewBuilder
    private var relatedBlock: some View {
        let related = viewModel.relatedSnippets(for: currentSnippet)
        if !related.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeaderView(title: "Related snippets")
                ForEach(related) { item in
                    Button { navigateToRelated = item } label: {
                        SnippetListCell(snippet: item, collection: viewModel.collection(for: item.collectionId))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private var toolsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ToolActionCell(title: "Versions", icon: "clock.arrow.circlepath", color: .snippetKeyword) { showVersions = true }
            ToolActionCell(title: "Line Notes", icon: "note.text", color: .snippetString) { showLineNotes = true }
            ToolActionCell(title: "Compare", icon: "arrow.left.arrow.right", color: .snippetKeyword) { showCompare = true }
            ToolActionCell(title: "Share", icon: "qrcode", color: .snippetString) { showShare = true }
        }
        .padding(.horizontal, 20)
    }

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button("Edit") { showEditSheet = true }
                .buttonStyle(PrimaryButtonStyle())
            Button("Delete") { showDeleteConfirmation = true }
                .buttonStyle(PrimaryButtonStyle(filled: false))
        }
        .padding(.horizontal, 20)
    }
}

/// Simple flow layout for tag pills
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }
        return (CGSize(width: maxWidth, height: y + rowHeight), positions)
    }
}
