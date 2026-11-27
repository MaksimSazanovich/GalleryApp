//
//  GalleryState.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Foundation

enum GalleryState: Equatable {
    case idle
    case empty
    case loading
    case loaded([Photo])
    case loadingMore
    case failed(Error)

    static func == (lhs: GalleryState, rhs: GalleryState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle),
            (.empty, .empty),
            (.loading, .loading),
            (.loadingMore, .loadingMore):
            return true

        case (.loaded(let lhsPhotos), .loaded(let rhsPhotos)):
            return lhsPhotos == rhsPhotos

        case (.failed(let lhsError), .failed(let rhsError)):
            return lhsError.localizedDescription == rhsError.localizedDescription

        default:
            return false
        }
    }
}
