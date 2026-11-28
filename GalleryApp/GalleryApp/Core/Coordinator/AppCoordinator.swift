//
//  AppCoordinator.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import UIKit

final class AppCoordinator: AppCoordinatorProtocol {
    private let window: UIWindow
    private var tabBarController: UITabBarController
    private let screenFactory: ScreenFactoryProtocol

    private var galleryNavigationController: UINavigationController?
    private var favouritesNavigationController: UINavigationController?

    init(window: UIWindow, tabBarController: UITabBarController, screenFactory: ScreenFactoryProtocol) {
        self.window = window
        self.tabBarController = tabBarController
        self.screenFactory = screenFactory
    }

    func start() {
        setupGalleryNavigationController()
        setupFavouritesNavigationController()

        guard let galleryNavigationController = galleryNavigationController,
        let favouritesNavigationController = favouritesNavigationController else { return }

        tabBarController.viewControllers = [galleryNavigationController, favouritesNavigationController]
        window.rootViewController = tabBarController
    }

    private func setupGalleryNavigationController() {
        galleryNavigationController = UINavigationController()
        guard let galleryNavigationController = galleryNavigationController else { return }
        let galleryScreen = screenFactory.makeGalleryScreen { [weak self] screen in
            self?.handleRoute(screen, in: galleryNavigationController)
        }
        galleryNavigationController.setViewControllers([galleryScreen], animated: false)
        galleryNavigationController.tabBarItem = UITabBarItem(
            title: "Gallery",
            image: UIImage(systemName: "photo.on.rectangle.angled.fill"),
            tag: 0
        )
    }

    private func setupFavouritesNavigationController() {
        favouritesNavigationController = UINavigationController()
        guard let favouritesNavigationController = favouritesNavigationController else { return }
        let favouritesScreen = screenFactory.makeFavouritesScreen { [weak self] screen in
            self?.handleRoute(screen, in: favouritesNavigationController)
        }
        favouritesNavigationController.setViewControllers([favouritesScreen], animated: false)
        favouritesNavigationController.tabBarItem = UITabBarItem(
            title: "Favourites",
            image: UIImage(systemName: "heart"),
            tag: 1
        )
    }

    private func handleRoute(_ screen: Screen, in navigationController: UINavigationController) {
        switch screen {
        case let .detail(photos, index):
            let screen = screenFactory.makeDetailScreen(photos: photos, index: index)
            navigationController.pushViewController(screen, animated: true)
        case .gallery, .favourites:
            break
        }
    }
}
