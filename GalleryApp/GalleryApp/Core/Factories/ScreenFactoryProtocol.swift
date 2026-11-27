//
//  ScreenFactoryProtocol.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

protocol ScreenFactoryProtocol {
    func makeGalleryScreen(onRoute: @escaping (Screen) -> Void) -> GalleryViewController
    func makeDetailScreen() -> DetailViewController
    func makeFavoritesScreen() -> FavoritesViewController
}
