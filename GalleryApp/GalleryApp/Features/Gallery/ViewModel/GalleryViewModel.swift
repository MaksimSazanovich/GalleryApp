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

    @Published private(set) var photos: [Photo] = []
    private var currentPage: Int = 1
    private var photosPerPage = 30

    init(unsplashService: UnsplashServiceProtocol) {
        self.unsplashService = unsplashService
    }

    func loadPhotos() async {
        do {
            let page = try await unsplashService.fetchPhotos(page: currentPage, perPage: photosPerPage)
            photos += page
        } catch {
            print(error.localizedDescription)
        }
    }
}
