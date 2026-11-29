//
//  FavouritesRepository.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Combine
import CoreData

final class FavouritesRepository: FavouritesRepositoryProtocol {
    private let viewContext: NSManagedObjectContext
    private let subject = CurrentValueSubject<[Photo], Never>([])

    var publisher: AnyPublisher<[Photo], Never> {
        subject.eraseToAnyPublisher()
    }

    init(viewContext: NSManagedObjectContext) {
        self.viewContext = viewContext
        subject.send((try? load()) ?? [])
    }

    func load() throws -> [Photo] {
        let fetchRequest = FavouritePhoto.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]

        let photos = try viewContext.fetch(fetchRequest)
        return photos.compactMap { $0.toDomain() }
    }

    func add(photo: Photo) throws {
        let entity = FavouritePhoto(context: viewContext)
        entity.id = photo.id
        entity.title = photo.title
        entity.photoDescription = photo.description
        entity.thumbURL = photo.thumbURL
        entity.imageURL = photo.imageURL
        entity.width = Double(photo.width)
        entity.height = Double(photo.height)
        entity.createdAt = Date()

        try viewContext.save()

        subject.send((try? load()) ?? [])
    }

    func remove(id: String) throws {
        let fetchRequest = FavouritePhoto.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", id)

        guard let photo = try viewContext.fetch(fetchRequest).first else {
            return
        }

        viewContext.delete(photo)
        try viewContext.save()

        subject.send((try? load()) ?? [])
    }
}
