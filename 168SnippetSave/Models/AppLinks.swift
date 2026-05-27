//
//  AppLinks.swift
//  168SnippetSave
//

import Foundation

enum AppLinks: String {
    case privacyPolicy = "https://www.termsfeed.com/live/2001acdd-6b20-4971-8710-0e2112c3ab00"
    case termsOfUse = "https://www.termsfeed.com/live/a2db983a-121d-44c5-ad8d-b94e03090828"

    var url: URL? {
        URL(string: rawValue)
    }
}
