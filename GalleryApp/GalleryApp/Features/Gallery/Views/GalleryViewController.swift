//
//  ViewController.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import UIKit

class GalleryViewController: UIViewController {
    private let viewModel: GalleryViewModel

    init(viewModel: GalleryViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        Task {
            await viewModel.loadPhotos()
        }
    }
}
