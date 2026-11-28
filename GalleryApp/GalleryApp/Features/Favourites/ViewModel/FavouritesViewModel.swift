//
//  FavouritesViewModel.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Foundation
final class FavouritesViewModel {
    private let repository: FavouritesRepositoryProtocol

    private var photos: [Photo] = []

    init(repository: FavouritesRepositoryProtocol) {
        self.repository = repository
    }

    func loadPhotos() {
        do {
            photos = try repository.load()
        } catch {

        }
        print(photos)
    }
}
