//
//  FavouritesRepositoryProtocol.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Combine

protocol FavouritesRepositoryProtocol {
    var publisher: AnyPublisher<[Photo], Never> { get }

    func load() throws -> [Photo]
    func add(photo: Photo) throws
    func remove(id: String) throws
}
