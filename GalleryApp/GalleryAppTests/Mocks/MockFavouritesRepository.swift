//
//  MockFavouritesRepository.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Combine
import Foundation
@testable import GalleryApp

final class MockFavouritesRepository: FavouritesRepositoryProtocol {
    private let subject = CurrentValueSubject<[Photo], Never>([])
    
    var publisher: AnyPublisher<[Photo], Never> {
        subject.eraseToAnyPublisher()
    }
    
    var stubbedPhotos: [Photo] = []
    var errorToThrow: Error?
    
    private(set) var addedPhotos: [Photo] = []
    private(set) var removedIDs: [String] = []
    
    func send(_ photos: [Photo]) {
        stubbedPhotos = photos
        subject.send(photos)
    }
    
    func load() throws -> [Photo] {
        if let errorToThrow { throw errorToThrow }
        return stubbedPhotos
    }
    
    func add(photo: Photo) throws {
        if let errorToThrow { throw errorToThrow }
        addedPhotos.append(photo)
        stubbedPhotos.append(photo)
        subject.send(stubbedPhotos)
    }
    
    func remove(id: String) throws {
        if let errorToThrow { throw errorToThrow }
        removedIDs.append(id)
        stubbedPhotos.removeAll { $0.id == id }
        subject.send(stubbedPhotos)
    }
}
