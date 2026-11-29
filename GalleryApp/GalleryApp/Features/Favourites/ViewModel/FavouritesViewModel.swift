//
//  FavouritesViewModel.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Combine
import Foundation

final class FavouritesViewModel {
    private let favouritesRepository: FavouritesRepositoryProtocol

    private(set) var photos: [Photo] = []
    private var cancellables: Set<AnyCancellable> = []

    @Published private(set) var state: FavouritesState = .idle
    var onRoute: ((Screen) -> Void)?

    init(favouritesRepository: FavouritesRepositoryProtocol) {
        self.favouritesRepository = favouritesRepository

        bindRepository()
    }

    private func bindRepository() {
        favouritesRepository.publisher
            .sink { [weak self] favourites in
                guard let self else { return }
                photos = favourites
                state = favourites.isEmpty ? .empty : .loaded
            }
            .store(in: &cancellables)
    }

    func loadPhotos() {
        do {
            photos = try favouritesRepository.load()

            if photos.isEmpty {
                state = .empty
            } else {
                state = .loaded
            }
        } catch {
            state = .failed(error)
        }
    }

    func didSelectPhoto(at index: Int) {
        guard photos.indices.contains(index) else { return }
        onRoute?(.detail(photos: photos, index: index))
    }

    func onRetry() {
        loadPhotos()
    }

    func removeFavourite(at index: Int) {
        guard photos.indices.contains(index) else { return }
        var currentPhoto = photos[index]
        currentPhoto.isFavourite = false

        do {
            try favouritesRepository.remove(id: currentPhoto.id)
        } catch {
            currentPhoto.isFavourite.toggle()
            print(error.localizedDescription)
        }
    }
}
