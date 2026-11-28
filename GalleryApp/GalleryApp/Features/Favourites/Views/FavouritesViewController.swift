//
//  FavouritesViewController.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import UIKit

class FavouritesViewController: UIViewController {
    private let viewModel: FavouritesViewModel

    init(viewModel: FavouritesViewModel) {
        self.viewModel = viewModel

        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

}
