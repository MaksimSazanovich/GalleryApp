//
//  DetailViewModel.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Combine
internal import Foundation

@MainActor
final class DetailViewModel {
    private(set) var photos: [Photo]
    private(set) var index: Int
    @Published private(set) var currentPhoto: Photo

    private let favouritesRepository: FavouritesRepositoryProtocol

    init(photos: [Photo], index: Int, favouritesRepository: FavouritesRepositoryProtocol) {
        self.photos = photos
        self.index = index
        self.currentPhoto = photos[index]
        self.favouritesRepository = favouritesRepository
    }

    func didMove(to page: Int) {
        guard photos.indices.contains(page) else { return }
        index = page
        currentPhoto = photos[index]
    }

    func didTapFavourite() {
        currentPhoto.isFavourite.toggle()
        photos[index] = currentPhoto

        do {
            if currentPhoto.isFavourite {
                try favouritesRepository.add(photo: currentPhoto)
            } else {
                try favouritesRepository.remove(id: currentPhoto.id)
            }
        } catch {
            currentPhoto.isFavourite.toggle()
            photos[index] = currentPhoto
            print(error.localizedDescription)
        }
    }
}
