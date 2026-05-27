//
//  TagMetadata.swift
//  168SnippetSave
//

import SwiftUI

enum TagCategory: String, CaseIterable, Codable, Identifiable {
    case frontend = "Frontend"
    case backend = "Backend"
    case utils = "Utils"
    case devops = "DevOps"
    case other = "Other"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .frontend: return "display"
        case .backend: return "server.rack"
        case .utils: return "wrench.and.screwdriver"
        case .devops: return "gearshape.2"
        case .other: return "tag"
        }
    }

    var defaultColorHex: String {
        switch self {
        case .frontend: return "1475E1"
        case .backend: return "16FF16"
        case .utils: return "FF9500"
        case .devops: return "BF5AF2"
        case .other: return "8E8E93"
        }
    }
}

struct TagMetadata: Codable, Hashable {
    var category: TagCategory
    var colorHex: String

    var color: Color {
        Color(hex: colorHex) ?? .snippetKeyword
    }
}
