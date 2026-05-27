//
//  UserGoals.swift
//  168SnippetSave
//

import Foundation

struct UserGoals: Codable, Equatable {
    var targetSnippetCount: Int = 50
    var targetLanguageCount: Int = 5
    var targetTagCount: Int = 20
}
