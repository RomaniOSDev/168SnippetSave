//
//  AppLinkOpener.swift
//  168SnippetSave
//

import StoreKit
import UIKit

enum AppLinkOpener {
    static func open(_ link: AppLinks) {
        if let url = link.url {
            UIApplication.shared.open(url)
        }
    }

    static func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}
