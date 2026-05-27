//
//  CodeSnippet.swift
//  168SnippetSave
//

import Foundation

struct CodeSnippet: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var code: String
    var language: ProgrammingLanguage
    var tags: [String]
    var description: String
    var isFavorite: Bool
    let creationDate: Date
    var lastModifiedDate: Date
    var usageCount: Int
    var collectionId: UUID?
    var versions: [SnippetVersion]
    var lineNotes: [LineNote]

    enum CodingKeys: String, CodingKey {
        case id, title, code, language, tags, description, isFavorite
        case creationDate, lastModifiedDate, usageCount
        case collectionId, versions, lineNotes
    }

    init(
        id: UUID,
        title: String,
        code: String,
        language: ProgrammingLanguage,
        tags: [String],
        description: String,
        isFavorite: Bool,
        creationDate: Date,
        lastModifiedDate: Date,
        usageCount: Int,
        collectionId: UUID? = nil,
        versions: [SnippetVersion] = [],
        lineNotes: [LineNote] = []
    ) {
        self.id = id
        self.title = title
        self.code = code
        self.language = language
        self.tags = tags
        self.description = description
        self.isFavorite = isFavorite
        self.creationDate = creationDate
        self.lastModifiedDate = lastModifiedDate
        self.usageCount = usageCount
        self.collectionId = collectionId
        self.versions = versions
        self.lineNotes = lineNotes
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        code = try container.decode(String.self, forKey: .code)
        language = try container.decode(ProgrammingLanguage.self, forKey: .language)
        tags = try container.decode([String].self, forKey: .tags)
        description = try container.decode(String.self, forKey: .description)
        isFavorite = try container.decode(Bool.self, forKey: .isFavorite)
        creationDate = try container.decode(Date.self, forKey: .creationDate)
        lastModifiedDate = try container.decode(Date.self, forKey: .lastModifiedDate)
        usageCount = try container.decode(Int.self, forKey: .usageCount)
        collectionId = try container.decodeIfPresent(UUID.self, forKey: .collectionId)
        versions = try container.decodeIfPresent([SnippetVersion].self, forKey: .versions) ?? []
        lineNotes = try container.decodeIfPresent([LineNote].self, forKey: .lineNotes) ?? []
    }

    var preview: String {
        let firstLine = code.components(separatedBy: .newlines).first ?? ""
        if firstLine.count > 60 {
            return String(firstLine.prefix(60)) + "..."
        }
        return firstLine
    }

    static let maxVersions = 10
}
