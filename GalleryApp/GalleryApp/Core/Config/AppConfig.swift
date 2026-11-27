//
//  AppConfig.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Foundation

enum AppConfig {
    static var unsplashAccessKey: String? {
        guard
            let key = Bundle.main.object(forInfoDictionaryKey: "UnsplashAccessKey") as? String,
            !key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
            key != "YOUR_ACCESS_KEY",
            !key.hasPrefix("$(")
        else {
            return nil
        }
        return key
    }
}
