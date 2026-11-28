//
//  DetailViewModel.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Combine

@MainActor
final class DetailViewModel {
    private(set) var photos: [Photo]
    private(set) var index: Int
    @Published private(set) var currentPhoto: Photo

    init(photos: [Photo], index: Int) {
        self.photos = photos
        self.index = index
        self.currentPhoto = photos[index]
    }

    func didMove(to page: Int) {
        index = page
        currentPhoto = photos[index]
    }

    func didTapFavourite() {
        currentPhoto.isFavourite.toggle()
    }
}
