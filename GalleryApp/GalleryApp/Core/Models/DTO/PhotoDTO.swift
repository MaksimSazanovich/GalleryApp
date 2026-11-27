//
//  PhotoDTO.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Foundation

struct PhotoDTO: Decodable {
    let id: String

    let description: String?
    let altDescription: String?
    let shortDescription: String?

    let urls: PhotoURLsDTO

    enum CodingKeys: String, CodingKey {
        case id, description, urls
        case altDescription = "alt_description"
        case shortDescription = "short_description"
    }
}

struct PhotoURLsDTO: Decodable {
    let regular: String
    let thumb: String
}

extension PhotoDTO {
    func toDomain() -> Photo {
        Photo(
            id: id,
            title: [shortDescription, altDescription]
                .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
                .first { !$0.isEmpty } ?? "Untitled Photo",
            description: description,
            thumbURL: URL(string: urls.thumb),
            imageURL: URL(string: urls.regular)
        )
    }
}
