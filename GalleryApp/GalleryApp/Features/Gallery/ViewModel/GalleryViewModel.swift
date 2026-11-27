//
//  GalleryViewModel.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Combine
import Foundation

@MainActor
final class GalleryViewModel {
    private var unsplashService: UnsplashServiceProtocol

    private var photos: [Photo] = []
    private var currentPage: Int = 1
    private var photosPerPage = 30

    @Published private(set) var state: GalleryState = .idle

    var onRoute: ((Screen) -> Void)?

    init(unsplashService: UnsplashServiceProtocol) {
        self.unsplashService = unsplashService
    }

    func loadPhotos() async {
        guard state != .loading && state != .loadingMore else { return }
        let targetPage = photos.isEmpty ? 1 : currentPage + 1

        if !photos.isEmpty {
            state = .loadingMore
        } else {
            state = .loading
        }

        do {
            let page = try await unsplashService.fetchPhotos(page: targetPage, perPage: photosPerPage)
            let containedIDs = photos.map { $0.id }
            let uniquePagePhotos = page.filter { !containedIDs.contains($0.id) }
            photos.append(contentsOf: uniquePagePhotos)
            currentPage = targetPage

            if photos.isEmpty {
                state = .empty
            } else {
                state = .loaded(photos)
            }
        } catch {
            state = .failed(error)
        }
    }

    func refreshPhotos() async {
        guard state != .loading && state != .loadingMore else { return }

        currentPage = 1
        photos = []
        await loadPhotos()
    }

    func onRetry() {
        Task {
            await loadPhotos()
        }
    }

    func didSelectPhoto(at index: Int) {
        onRoute?(.detail(photos: photos, index: index))
    }
}
