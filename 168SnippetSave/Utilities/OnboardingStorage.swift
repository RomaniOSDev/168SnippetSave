//
//  OnboardingStorage.swift
//  168SnippetSave
//

import Foundation

enum OnboardingStorage {
    private static let key = "snippetsave_onboarding_completed"

    static var hasCompleted: Bool {
        get { UserDefaults.standard.bool(forKey: key) }
        set { UserDefaults.standard.set(newValue, forKey: key) }
    }

    static func markCompleted() {
        hasCompleted = true
    }
}
