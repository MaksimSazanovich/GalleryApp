//
//  Photo.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Foundation

struct Photo: Identifiable, Equatable {
    let id: String
    let title: String
    let description: String?
    let thumbURL: URL?
    let imageURL: URL?
}
