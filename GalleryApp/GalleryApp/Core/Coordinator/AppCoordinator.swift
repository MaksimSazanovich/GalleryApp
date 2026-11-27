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
    private var favoritesNavigationController: UINavigationController?

    init(window: UIWindow, tabBarController: UITabBarController, screenFactory: ScreenFactoryProtocol) {
        self.window = window
        self.tabBarController = tabBarController
        self.screenFactory = screenFactory
    }

    func start() {
        setupGalleryNavigationController()
        setupFavoritesNavigationController()

        guard let galleryNavigationController = galleryNavigationController,
        let favoritesNavigationController = favoritesNavigationController else { return }

        tabBarController.viewControllers = [galleryNavigationController, favoritesNavigationController]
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

    private func setupFavoritesNavigationController() {
        favoritesNavigationController = UINavigationController()
        guard let favoritesNavigationController = favoritesNavigationController else { return }
        let favoritesScreen = screenFactory.makeFavoritesScreen()
        favoritesNavigationController.setViewControllers([favoritesScreen], animated: false)
        favoritesNavigationController.tabBarItem = UITabBarItem(
            title: "Favorites",
            image: UIImage(systemName: "heart"),
            tag: 1
        )
    }

    private func handleRoute(_ screen: Screen, in navigationController: UINavigationController) {
        switch screen {
        case let .detail(photos, index):
            let screen = screenFactory.makeDetailScreen()
            navigationController.pushViewController(screen, animated: true)
        case .gallery, .favorites:
            break
        }
    }
}
