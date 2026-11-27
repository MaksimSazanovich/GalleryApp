//
//  ScreenFactory.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import UIKit

@MainActor
final class ScreenFactory: ScreenFactoryProtocol {
    func makeGalleryScreen(onRoute: @escaping (Screen) -> Void) -> GalleryViewController {
        let networkService: NetworkServiceProtocol = NetworkService()
        let unsplashService: UnsplashServiceProtocol = UnsplashService(networkService: networkService)
        let viewModel = GalleryViewModel(unsplashService: unsplashService)

        viewModel.onRoute = onRoute

        return GalleryViewController(viewModel: viewModel)
    }

    func makeDetailScreen() -> DetailViewController {
        return DetailViewController()
    }

    func makeFavoritesScreen() -> FavoritesViewController {
        return FavoritesViewController()
    }
}
