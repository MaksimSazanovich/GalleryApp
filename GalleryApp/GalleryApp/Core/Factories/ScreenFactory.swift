//
//  ScreenFactory.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import UIKit

@MainActor
final class ScreenFactory: ScreenFactoryProtocol {

    private let networkService: NetworkServiceProtocol
    private let unsplashService: UnsplashServiceProtocol
    private let coreDataStack: CoreDataStack

    private let favouritesRepository: FavouritesRepository

    init(
        networkService: NetworkServiceProtocol = NetworkService(),
        unsplashService: UnsplashServiceProtocol? = nil,
        coreDataStack: CoreDataStack = CoreDataStack(),
        favouritesRepository: FavouritesRepository? = nil
    ) {
        self.networkService = networkService
        self.unsplashService = unsplashService ?? UnsplashService(networkService: networkService)
        self.coreDataStack = coreDataStack

        self.favouritesRepository = favouritesRepository
        ?? FavouritesRepository(viewContext: coreDataStack.viewContext)
    }

    func makeGalleryScreen(onRoute: @escaping (Screen) -> Void) -> GalleryViewController {
        let viewModel = GalleryViewModel(
            unsplashService: unsplashService,
            favouritesRepository: favouritesRepository
        )

        viewModel.onRoute = onRoute

        return GalleryViewController(viewModel: viewModel)
    }

    func makeDetailScreen(photos: [Photo], index: Int) -> DetailViewController {
        let viewModel = DetailViewModel(
            photos: photos,
            index: index,
            favouritesRepository: favouritesRepository
        )

        return DetailViewController(viewModel: viewModel)
    }

    func makeFavouritesScreen(onRoute: @escaping (Screen) -> Void) -> FavouritesViewController {
        let viewModel = FavouritesViewModel(favouritesRepository: favouritesRepository)

        viewModel.onRoute = onRoute

        return FavouritesViewController(viewModel: viewModel)
    }
}
