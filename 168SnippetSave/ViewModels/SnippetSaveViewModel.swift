//
//  SnippetSaveViewModel.swift
//  168SnippetSave
//

import Foundation
import Combine
import SwiftUI
import UIKit

final class SnippetSaveViewModel: ObservableObject {
    @Published var snippets: [CodeSnippet] = []
    @Published var collections: [SnippetCollection] = []
    @Published var tagMetadata: [String: TagMetadata] = [:]
    @Published var searchText: String = ""
    @Published var searchHistory: [String] = []
    @Published var selectedLanguage: ProgrammingLanguage?
    @Published var selectedTag: String?
    @Published var selectedCollectionId: UUID?
    @Published var libraryFilters = LibraryFilters()
    @Published var sortOption: SnippetSortOption = .lastModified
    @Published var goals = UserGoals()
    @Published var activityDates: Set<String> = []
    @Published var lastDeletedSnippet: CodeSnippet?
    @Published var showUndoBanner = false

    private var undoWorkItem: DispatchWorkItem?

    // MARK: - Stats

    var totalSnippets: Int { snippets.count }
    var totalLanguages: Int { Set(snippets.map(\.language)).count }
    var totalTags: Int { Set(snippets.flatMap(\.tags)).count }
    var favoriteCount: Int { snippets.filter(\.isFavorite).count }
    var totalCopies: Int { snippets.reduce(0) { $0 + $1.usageCount } }
    var favoriteSnippets: [CodeSnippet] { snippets.filter(\.isFavorite) }

    var currentStreak: Int {
        let calendar = Calendar.current
        var streak = 0
        var date = calendar.startOfDay(for: Date())
        while activityDates.contains(dayKey(for: date)) {
            streak += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: date) else { break }
            date = prev
        }
        return streak
    }

    var topCopiedSnippets: [CodeSnippet] {
        snippets.sorted { $0.usageCount > $1.usageCount }.prefix(5).map { $0 }
    }

    var recentSnippets: [CodeSnippet] {
        snippets.sorted { $0.lastModifiedDate > $1.lastModifiedDate }.prefix(4).map { $0 }
    }

    var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<22: return "Good evening"
        default: return "Good night"
        }
    }

    var modifiedThisWeekCount: Int {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return snippets.filter { $0.lastModifiedDate >= weekAgo }.count
    }

    var filteredSnippets: [CodeSnippet] {
        var result = snippets

        if let collectionId = selectedCollectionId {
            result = result.filter { $0.collectionId == collectionId }
        }

        if let language = selectedLanguage {
            result = result.filter { $0.language == language }
        }

        if let tag = selectedTag {
            result = result.filter { $0.tags.contains(tag) }
        }

        if libraryFilters.favoritesOnly {
            result = result.filter(\.isFavorite)
        }

        if libraryFilters.recentlyModifiedOnly {
            let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
            result = result.filter { $0.lastModifiedDate >= weekAgo }
        }

        if !libraryFilters.selectedTags.isEmpty {
            result = result.filter { snippet in
                libraryFilters.selectedTags.allSatisfy { snippet.tags.contains($0) }
            }
        }

        if !searchText.isEmpty {
            result = result.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.code.localizedCaseInsensitiveContains(searchText) ||
                $0.tags.contains(where: { $0.localizedCaseInsensitiveContains(searchText) })
            }
        }

        return sortSnippets(result)
    }

    var allTags: [String] { Set(snippets.flatMap(\.tags)).sorted() }

    func tagCount(_ tag: String) -> Int {
        snippets.filter { $0.tags.contains(tag) }.count
    }

    func snippetsByTag(_ tag: String) -> [CodeSnippet] {
        snippets.filter { $0.tags.contains(tag) }
    }

    func metadata(for tag: String) -> TagMetadata {
        tagMetadata[tag] ?? TagMetadata(category: .other, colorHex: TagCategory.other.defaultColorHex)
    }

    func collection(for id: UUID?) -> SnippetCollection? {
        guard let id else { return nil }
        return collections.first { $0.id == id }
    }

    func snippetCount(in collectionId: UUID) -> Int {
        snippets.filter { $0.collectionId == collectionId }.count
    }

    // MARK: - Related snippets

    func relatedSnippets(for snippet: CodeSnippet, limit: Int = 5) -> [CodeSnippet] {
        snippets
            .filter { $0.id != snippet.id }
            .map { other -> (CodeSnippet, Int) in
                let sharedTags = Set(snippet.tags).intersection(other.tags).count
                let sameLang = snippet.language == other.language ? 1 : 0
                let sameCollection = snippet.collectionId == other.collectionId && snippet.collectionId != nil ? 2 : 0
                return (other, sharedTags * 3 + sameLang + sameCollection)
            }
            .filter { $0.1 > 0 }
            .sorted { $0.1 > $1.1 }
            .prefix(limit)
            .map(\.0)
    }

    // MARK: - Auto tags

    func suggestedTags(title: String, language: ProgrammingLanguage, code: String, existing: [String]) -> [String] {
        var suggestions: Set<String> = []
        suggestions.insert(language.rawValue.lowercased())
        let words = (title + " " + code)
            .lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { $0.count > 3 }
        for word in words.prefix(8) {
            suggestions.insert(word)
        }
        let common = ["function", "class", "struct", "algorithm", "api", "async", "database", "ui", "test"]
        for tag in common where code.lowercased().contains(tag) {
            suggestions.insert(tag)
        }
        return suggestions.subtracting(existing).sorted().prefix(6).map { $0 }
    }

    // MARK: - Search history

    func commitSearch() {
        let query = searchText.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return }
        searchHistory.removeAll { $0 == query }
        searchHistory.insert(query, at: 0)
        if searchHistory.count > 10 { searchHistory = Array(searchHistory.prefix(10)) }
        saveSearchHistory()
    }

    func clearSearchHistory() {
        searchHistory = []
        saveSearchHistory()
    }

    // MARK: - Language stats

    struct LanguageStat: Identifiable {
        let id = UUID()
        let name: String
        let icon: String
        let color: Color
        let count: Int
    }

    var languageStats: [LanguageStat] {
        Dictionary(grouping: snippets, by: \.language)
            .map { language, items in
                LanguageStat(name: language.rawValue, icon: language.icon, color: language.color, count: items.count)
            }
            .sorted { $0.count > $1.count }
    }

    struct WeeklyActivity: Identifiable {
        let id = UUID()
        let day: String
        let count: Int
    }

    var weeklyActivity: [WeeklyActivity] {
        let calendar = Calendar.current
        let today = Date()
        return (0..<7)
            .compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }
            .reversed()
            .map { date in
                let count = snippets.filter { calendar.isDate($0.creationDate, inSameDayAs: date) }.count
                let formatter = DateFormatter()
                formatter.dateFormat = "E"
                formatter.locale = Locale(identifier: "en_US")
                return WeeklyActivity(day: formatter.string(from: date), count: count)
            }
    }

    // MARK: - Goals progress

    var snippetGoalProgress: Double {
        guard goals.targetSnippetCount > 0 else { return 0 }
        return min(Double(totalSnippets) / Double(goals.targetSnippetCount), 1)
    }

    var languageGoalProgress: Double {
        guard goals.targetLanguageCount > 0 else { return 0 }
        return min(Double(totalLanguages) / Double(goals.targetLanguageCount), 1)
    }

    var tagGoalProgress: Double {
        guard goals.targetTagCount > 0 else { return 0 }
        return min(Double(totalTags) / Double(goals.targetTagCount), 1)
    }

    // MARK: - CRUD

    func addSnippet(_ snippet: CodeSnippet) {
        snippets.append(snippet)
        recordActivity()
        saveAll()
    }

    func updateSnippet(_ snippet: CodeSnippet, saveVersion: Bool = true) {
        guard let index = snippets.firstIndex(where: { $0.id == snippet.id }) else { return }
        if saveVersion {
            pushVersion(for: snippets[index])
        }
        var updated = snippet
        updated.lastModifiedDate = Date()
        snippets[index] = updated
        recordActivity()
        saveAll()
    }

    func deleteSnippet(_ snippet: CodeSnippet, allowUndo: Bool = true) {
        snippets.removeAll { $0.id == snippet.id }
        if allowUndo {
            lastDeletedSnippet = snippet
            showUndoBanner = true
            undoWorkItem?.cancel()
            let work = DispatchWorkItem { [weak self] in
                self?.lastDeletedSnippet = nil
                self?.showUndoBanner = false
            }
            undoWorkItem = work
            DispatchQueue.main.asyncAfter(deadline: .now() + 5, execute: work)
        }
        saveAll()
    }

    func undoDelete() {
        guard let snippet = lastDeletedSnippet else { return }
        snippets.append(snippet)
        lastDeletedSnippet = nil
        showUndoBanner = false
        undoWorkItem?.cancel()
        saveAll()
    }

    func duplicateSnippet(_ snippet: CodeSnippet) {
        let now = Date()
        let copy = CodeSnippet(
            id: UUID(),
            title: snippet.title + " (Copy)",
            code: snippet.code,
            language: snippet.language,
            tags: snippet.tags,
            description: snippet.description,
            isFavorite: false,
            creationDate: now,
            lastModifiedDate: now,
            usageCount: 0,
            collectionId: snippet.collectionId,
            versions: [],
            lineNotes: snippet.lineNotes
        )
        addSnippet(copy)
    }

    func toggleFavorite(_ snippet: CodeSnippet) {
        guard let index = snippets.firstIndex(where: { $0.id == snippet.id }) else { return }
        snippets[index].isFavorite.toggle()
        snippets[index].lastModifiedDate = Date()
        recordActivity()
        saveAll()
    }

    func incrementUsage(_ snippet: CodeSnippet) {
        guard let index = snippets.firstIndex(where: { $0.id == snippet.id }) else { return }
        snippets[index].usageCount += 1
        recordActivity()
        saveAll()
    }

    func copyToClipboard(_ code: String, from snippet: CodeSnippet) {
        UIPasteboard.general.string = code
        incrementUsage(snippet)
    }

    // MARK: - Versions

    private func pushVersion(for snippet: CodeSnippet) {
        guard let index = snippets.firstIndex(where: { $0.id == snippet.id }) else { return }
        let version = SnippetVersion(
            id: UUID(),
            savedAt: Date(),
            title: snippet.title,
            code: snippet.code,
            language: snippet.language,
            tags: snippet.tags,
            snippetDescription: snippet.description
        )
        snippets[index].versions.insert(version, at: 0)
        if snippets[index].versions.count > CodeSnippet.maxVersions {
            snippets[index].versions = Array(snippets[index].versions.prefix(CodeSnippet.maxVersions))
        }
    }

    func restoreVersion(_ version: SnippetVersion, to snippetId: UUID) {
        guard let index = snippets.firstIndex(where: { $0.id == snippetId }) else { return }
        pushVersion(for: snippets[index])
        snippets[index].title = version.title
        snippets[index].code = version.code
        snippets[index].language = version.language
        snippets[index].tags = version.tags
        snippets[index].description = version.snippetDescription
        snippets[index].lastModifiedDate = Date()
        recordActivity()
        saveAll()
    }

    // MARK: - Line notes

    func setLineNote(snippetId: UUID, lineNumber: Int, note: String) {
        guard let index = snippets.firstIndex(where: { $0.id == snippetId }) else { return }
        if let noteIndex = snippets[index].lineNotes.firstIndex(where: { $0.lineNumber == lineNumber }) {
            if note.isEmpty {
                snippets[index].lineNotes.remove(at: noteIndex)
            } else {
                snippets[index].lineNotes[noteIndex].note = note
            }
        } else if !note.isEmpty {
            snippets[index].lineNotes.append(LineNote(lineNumber: lineNumber, note: note))
            snippets[index].lineNotes.sort { $0.lineNumber < $1.lineNumber }
        }
        snippets[index].lastModifiedDate = Date()
        saveAll()
    }

    // MARK: - Collections

    func addCollection(name: String, icon: String = "folder.fill", colorHex: String = "1475E1") {
        let collection = SnippetCollection(id: UUID(), name: name, icon: icon, colorHex: colorHex)
        collections.append(collection)
        saveCollections()
    }

    func deleteCollection(_ collection: SnippetCollection) {
        collections.removeAll { $0.id == collection.id }
        for index in snippets.indices where snippets[index].collectionId == collection.id {
            snippets[index].collectionId = nil
        }
        saveAll()
    }

    // MARK: - Tag metadata

    func setTagMetadata(_ tag: String, category: TagCategory, colorHex: String? = nil) {
        tagMetadata[tag] = TagMetadata(
            category: category,
            colorHex: colorHex ?? category.defaultColorHex
        )
        saveTagMetadata()
    }

    // MARK: - Import / Export

    func exportData() -> Data? {
        let payload = AppDataExport(
            snippets: snippets,
            collections: collections,
            tagMetadata: tagMetadata,
            exportedAt: Date()
        )
        return try? JSONEncoder().encode(payload)
    }

    func importData(from data: Data, merge: Bool) -> Bool {
        guard let payload = try? JSONDecoder().decode(AppDataExport.self, from: data) else { return false }
        if merge {
            let existingIds = Set(snippets.map(\.id))
            snippets.append(contentsOf: payload.snippets.filter { !existingIds.contains($0.id) })
            let existingCollectionIds = Set(collections.map(\.id))
            collections.append(contentsOf: payload.collections.filter { !existingCollectionIds.contains($0.id) })
            for (tag, meta) in payload.tagMetadata where tagMetadata[tag] == nil {
                tagMetadata[tag] = meta
            }
        } else {
            snippets = payload.snippets
            collections = payload.collections.isEmpty ? defaultCollections() : payload.collections
            tagMetadata = payload.tagMetadata
        }
        recordActivity()
        saveAll()
        return true
    }

    func shareText(for snippet: CodeSnippet) -> String {
        """
        \(snippet.title)
        Language: \(snippet.language.rawValue)
        Tags: \(snippet.tags.joined(separator: ", "))

        \(snippet.code)
        """
    }

    // MARK: - Sorting

    private func sortSnippets(_ items: [CodeSnippet]) -> [CodeSnippet] {
        switch sortOption {
        case .lastModified:
            return items.sorted { $0.lastModifiedDate > $1.lastModifiedDate }
        case .dateCreated:
            return items.sorted { $0.creationDate > $1.creationDate }
        case .title:
            return items.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        case .language:
            return items.sorted { $0.language.rawValue < $1.language.rawValue }
        case .usageCount:
            return items.sorted { $0.usageCount > $1.usageCount }
        }
    }

    var activeFiltersCount: Int {
        var count = 0
        if libraryFilters.favoritesOnly { count += 1 }
        if libraryFilters.recentlyModifiedOnly { count += 1 }
        if !libraryFilters.selectedTags.isEmpty { count += 1 }
        if selectedLanguage != nil { count += 1 }
        if selectedCollectionId != nil { count += 1 }
        return count
    }

    func resetFilters() {
        libraryFilters = LibraryFilters()
        selectedLanguage = nil
        selectedCollectionId = nil
        selectedTag = nil
    }

    // MARK: - Activity

    private func recordActivity() {
        let key = dayKey(for: Date())
        activityDates.insert(key)
        saveActivityDates()
    }

    private func dayKey(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }

    // MARK: - Persistence

    private let snippetsKey = "snippetsave_snippets"
    private let collectionsKey = "snippetsave_collections"
    private let tagMetadataKey = "snippetsave_tag_metadata"
    private let searchHistoryKey = "snippetsave_search_history"
    private let goalsKey = "snippetsave_goals"
    private let activityKey = "snippetsave_activity_dates"
    private let sortKey = "snippetsave_sort"
    private let filtersKey = "snippetsave_filters"

    func saveAll() {
        saveSnippets()
        saveCollections()
        saveTagMetadata()
        saveGoals()
        UserDefaults.standard.set(sortOption.rawValue, forKey: sortKey)
        if let encoded = try? JSONEncoder().encode(libraryFilters) {
            UserDefaults.standard.set(encoded, forKey: filtersKey)
        }
    }

    private func saveSnippets() {
        if let encoded = try? JSONEncoder().encode(snippets) {
            UserDefaults.standard.set(encoded, forKey: snippetsKey)
        }
    }

    private func saveCollections() {
        if let encoded = try? JSONEncoder().encode(collections) {
            UserDefaults.standard.set(encoded, forKey: collectionsKey)
        }
    }

    private func saveTagMetadata() {
        if let encoded = try? JSONEncoder().encode(tagMetadata) {
            UserDefaults.standard.set(encoded, forKey: tagMetadataKey)
        }
    }

    private func saveSearchHistory() {
        UserDefaults.standard.set(searchHistory, forKey: searchHistoryKey)
    }

    private func saveGoals() {
        if let encoded = try? JSONEncoder().encode(goals) {
            UserDefaults.standard.set(encoded, forKey: goalsKey)
        }
    }

    private func saveActivityDates() {
        UserDefaults.standard.set(Array(activityDates), forKey: activityKey)
    }

    func loadFromUserDefaults() {
        if let data = UserDefaults.standard.data(forKey: snippetsKey),
           let decoded = try? JSONDecoder().decode([CodeSnippet].self, from: data) {
            snippets = decoded
        }

        if let data = UserDefaults.standard.data(forKey: collectionsKey),
           let decoded = try? JSONDecoder().decode([SnippetCollection].self, from: data) {
            collections = decoded
        } else {
            collections = defaultCollections()
        }

        if let data = UserDefaults.standard.data(forKey: tagMetadataKey),
           let decoded = try? JSONDecoder().decode([String: TagMetadata].self, from: data) {
            tagMetadata = decoded
        }

        searchHistory = UserDefaults.standard.stringArray(forKey: searchHistoryKey) ?? []

        if let data = UserDefaults.standard.data(forKey: goalsKey),
           let decoded = try? JSONDecoder().decode(UserGoals.self, from: data) {
            goals = decoded
        }

        if let dates = UserDefaults.standard.stringArray(forKey: activityKey) {
            activityDates = Set(dates)
        }

        if let raw = UserDefaults.standard.string(forKey: sortKey),
           let option = SnippetSortOption(rawValue: raw) {
            sortOption = option
        }

        if let data = UserDefaults.standard.data(forKey: filtersKey),
           let decoded = try? JSONDecoder().decode(LibraryFilters.self, from: data) {
            libraryFilters = decoded
        }

        if snippets.isEmpty {
            loadDemoData()
            saveAll()
        }
    }

    private func defaultCollections() -> [SnippetCollection] {
        [
            SnippetCollection(id: UUID(), name: "General", icon: "folder.fill", colorHex: "1475E1"),
            SnippetCollection(id: UUID(), name: "Work", icon: "briefcase.fill", colorHex: "16FF16"),
            SnippetCollection(id: UUID(), name: "Learning", icon: "book.fill", colorHex: "FF9500")
        ]
    }

    private func loadDemoData() {
        let generalId = collections.first?.id
        snippets = [
            CodeSnippet(
                id: UUID(),
                title: "Singleton Pattern",
                code: """
                final class Singleton {
                    static let shared = Singleton()
                    private init() {}

                    func doSomething() {
                        print("Doing something")
                    }
                }
                """,
                language: .swift,
                tags: ["design-patterns", "singleton", "swift"],
                description: "Swift singleton pattern implementation",
                isFavorite: true,
                creationDate: Date().addingTimeInterval(-86400 * 7),
                lastModifiedDate: Date().addingTimeInterval(-86400 * 2),
                usageCount: 5,
                collectionId: generalId
            ),
            CodeSnippet(
                id: UUID(),
                title: "Quick Sort",
                code: """
                def quicksort(arr):
                    if len(arr) <= 1:
                        return arr
                    pivot = arr[len(arr) // 2]
                    left = [x for x in arr if x < pivot]
                    middle = [x for x in arr if x == pivot]
                    right = [x for x in arr if x > pivot]
                    return quicksort(left) + middle + quicksort(right)
                """,
                language: .python,
                tags: ["algorithm", "sorting", "python"],
                description: "Quick sort algorithm in Python",
                isFavorite: false,
                creationDate: Date().addingTimeInterval(-86400 * 14),
                lastModifiedDate: Date().addingTimeInterval(-86400 * 14),
                usageCount: 3,
                collectionId: collections.count > 1 ? collections[1].id : generalId
            )
        ]
        setTagMetadata("swift", category: .backend)
        setTagMetadata("python", category: .backend)
        setTagMetadata("algorithm", category: .utils)
        recordActivity()
    }
}
