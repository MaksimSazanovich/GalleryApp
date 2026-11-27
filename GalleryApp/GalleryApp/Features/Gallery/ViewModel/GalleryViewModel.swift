//
//  GalleryViewModel.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Foundation

final class GalleryViewModel {
    private var unsplashService: UnsplashServiceProtocol
    private var photos: [Photo] = []
    private var currentPage: Int = 1
    private var photosPerPage = 30

    init(unsplashService: UnsplashServiceProtocol) {
        self.unsplashService = unsplashService
    }

    func loadPhotos() async {
        do {
            let page = try await unsplashService.fetchPhotos(page: currentPage, perPage: photosPerPage)
            photos += page
            print(photos)
        } catch {
            print(error.localizedDescription)
        }
    }
}
