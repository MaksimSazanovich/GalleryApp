//
//  Screen.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Foundation

enum Screen {
    case gallery
    case detail(photos: [Photo], index: Int)
    case favourites
}
