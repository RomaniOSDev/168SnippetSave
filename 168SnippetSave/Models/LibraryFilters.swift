//
//  LibraryFilters.swift
//  168SnippetSave
//

import Foundation

enum SnippetSortOption: String, CaseIterable, Identifiable {
    case lastModified = "Last Modified"
    case dateCreated = "Date Created"
    case title = "Title"
    case language = "Language"
    case usageCount = "Most Copied"

    var id: String { rawValue }
}

struct LibraryFilters: Codable, Equatable {
    var favoritesOnly = false
    var recentlyModifiedOnly = false
    var selectedTags: [String] = []
}
