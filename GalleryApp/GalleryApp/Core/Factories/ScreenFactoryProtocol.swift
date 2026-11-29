//
//  ScreenFactoryProtocol.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

protocol ScreenFactoryProtocol {
    func makeGalleryScreen(onRoute: @escaping (Screen) -> Void) -> GalleryViewController
    func makeDetailScreen(photos: [Photo], index: Int) -> DetailViewController
    func makeFavouritesScreen(onRoute: @escaping (Screen) -> Void) -> FavouritesViewController
}
