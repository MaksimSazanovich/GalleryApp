//
//  FavouritesState.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Foundation

enum FavouritesState {
    case idle
    case loaded
    case empty
    case failed(Error)
}
