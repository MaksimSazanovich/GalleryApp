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

    let width: Int
    let height: Int

    enum CodingKeys: String, CodingKey {
        case id, description, urls, height, width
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
        let rawTitle = [shortDescription, altDescription]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .first { !$0.isEmpty } ?? "Untitled Photo"

        return Photo(
            id: id,
            title: rawTitle.prefix(1).uppercased() + rawTitle.dropFirst(),
            description: description,
            thumbURL: URL(string: urls.thumb),
            imageURL: URL(string: urls.regular),
            width: CGFloat(width),
            height: CGFloat(height)
        )
    }
}
