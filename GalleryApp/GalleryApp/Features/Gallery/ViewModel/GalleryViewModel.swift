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
    private let unsplashService: UnsplashServiceProtocol
    private let favouritesRepository: FavouritesRepositoryProtocol

    private var photos: [Photo] = []
    private var currentPage: Int = 1
    private var photosPerPage = 30

    private var favouriteIDs: Set<String> = []
    private var cancellables: Set<AnyCancellable> = []

    @Published private(set) var state: GalleryState = .idle

    var onRoute: ((Screen) -> Void)?

    init(
        unsplashService: UnsplashServiceProtocol,
        favouritesRepository: FavouritesRepositoryProtocol
    ) {
        self.unsplashService = unsplashService
        self.favouritesRepository = favouritesRepository

        bindRepository()
    }

    private func bindRepository() {
        favouritesRepository.publisher
            .sink { [weak self] favourites in
                guard let self else { return }
                let ids = Set(favourites.map(\.id))
                self.favouriteIDs = ids
                self.applyFavourites(ids: ids)
            }
            .store(in: &cancellables)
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
            var uniquePagePhotos = page.filter { !containedIDs.contains($0.id) }

            uniquePagePhotos = uniquePagePhotos.map { photo in
                var updatedPhoto = photo
                updatedPhoto.isFavourite = favouriteIDs.contains(photo.id)
                return updatedPhoto
            }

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

    func applyFavourites(ids: Set<String>) {
        guard !photos.isEmpty else { return }

        photos = photos.map { photo in
            var updatedPhoto = photo
            updatedPhoto.isFavourite = ids.contains(photo.id)
            return updatedPhoto
        }

        state = .loaded(photos)
    }

    func toggleFavourite(at index: Int) {
        var currentPhoto = photos[index]
        currentPhoto.isFavourite.toggle()

        do {
            if currentPhoto.isFavourite {
                try favouritesRepository.add(photo: currentPhoto)
            } else {
                try favouritesRepository.remove(id: currentPhoto.id)
            }
        } catch {
            currentPhoto.isFavourite.toggle()
            print(error.localizedDescription)
        }
    }
}
