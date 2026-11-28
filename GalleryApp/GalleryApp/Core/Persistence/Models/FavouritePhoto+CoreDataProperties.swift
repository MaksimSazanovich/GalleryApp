//
//  FavouritePhoto+CoreDataProperties.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//
//

public import CoreData
public import Foundation

public typealias FavouritePhotoCoreDataPropertiesSet = NSSet

extension FavouritePhoto {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<FavouritePhoto> {
        return NSFetchRequest<FavouritePhoto>(entityName: "FavouritePhoto")
    }

    @NSManaged public var id: String?
    @NSManaged public var title: String?
    @NSManaged public var photoDescription: String?
    @NSManaged public var thumbURL: URL?
    @NSManaged public var imageURL: URL?
    @NSManaged public var width: Double
    @NSManaged public var height: Double
    @NSManaged public var createdAt: Date?

}

extension FavouritePhoto : Identifiable {

}

extension FavouritePhoto {
    func toDomain() -> Photo? {
        guard let id, let title else { return nil }

        return Photo(
            id: id,
            title: title,
            description: photoDescription,
            thumbURL: thumbURL,
            imageURL: imageURL,
            width: width,
            height: height,
            isFavourite: true
        )
    }
}
