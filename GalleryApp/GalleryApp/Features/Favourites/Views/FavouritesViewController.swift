//
//  FavouritesViewController.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Combine
import Kingfisher
import SnapKit
import UIKit

class FavouritesViewController: UIViewController {
    private let viewModel: FavouritesViewModel
    private var cancellables: Set<AnyCancellable> = []

    private lazy var collectionView: PhotoGridCollectionView = {
        let collectionView = PhotoGridCollectionView()

        collectionView.dataSource = self
        collectionView.delegate = self

        return collectionView
    }()

    private let emptyStateLabel: UILabel = {
        let label = UILabel()

        label.text = "There are no photos\n in your favorites yet"
        label.font = .preferredFont(forTextStyle: .title2)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.isHidden = true

        return label
    }()

    init(viewModel: FavouritesViewModel) {
        self.viewModel = viewModel

        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        setupTitle()
        setupCollectionView()
        setupEmptyStateLabel()

        bindViewModel()

        viewModel.loadPhotos()
    }

    private func bindViewModel() {
        viewModel.$state
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                self?.render(state: state)
            }
            .store(in: &cancellables)
    }

    // MARK: Setup

    private func setupTitle() {
        navigationController?.navigationBar.prefersLargeTitles = true
        title = "Favourites"
    }

    private func setupCollectionView() {
        view.addSubview(collectionView)

        collectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupEmptyStateLabel() {
        view.addSubview(emptyStateLabel)

        emptyStateLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(16)
        }
    }

    // MARK: State

    private func render(state: FavouritesState) {
        switch state {
        case .idle:
            break
        case .empty:
            showEmpty()
        case .loaded:
            showContent()
        case let .failed(error):
            showFailed(error: error)
        }
    }

    private func showEmpty() {
        collectionView.reloadData()
        emptyStateLabel.isHidden = false
    }

    private func showContent() {
        collectionView.reloadData()
        emptyStateLabel.isHidden = true
    }

    private func showFailed(error: Error) {
        collectionView.reloadData()
        emptyStateLabel.isHidden = true

        guard presentedViewController == nil else { return }

        let alertController = UIAlertController(
            title: "Unable to Load Photos",
            message: error.localizedDescription,
            preferredStyle: .alert
        )

        alertController.addAction(UIAlertAction(title: "Retry", style: .default) { [weak self] _ in
            self?.viewModel.onRetry()
        })
        alertController.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        self.present(alertController, animated: true)
    }
}

// MARK: UICollectionViewDataSource

extension FavouritesViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel.photos.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: PhotoCell.reuseIdentifier,
            for: indexPath
        ) as? PhotoCell else {
            return UICollectionViewCell()
        }
        cell.configure(model: viewModel.photos[indexPath.item])
        return cell
    }
}

// MARK: UICollectionViewDelegate

extension FavouritesViewController: UICollectionViewDelegate {

    func collectionView(
        _ collectionView: UICollectionView,
        didSelectItemAt indexPath: IndexPath
    ) {
        viewModel.didSelectPhoto(at: indexPath.item)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        contextMenuConfigurationForItemsAt indexPaths: [IndexPath],
        point: CGPoint
    ) -> UIContextMenuConfiguration? {
        guard let indexPath = indexPaths.first,
              indexPath.item < viewModel.photos.count else {
            return nil
        }

        let photo = viewModel.photos[indexPath.item]

        return UIContextMenuConfiguration(
            identifier: indexPath as NSCopying,
            previewProvider: {
                let previewViewController = UIViewController()
                let imageView: UIImageView = {
                    let imageView = UIImageView()

                    imageView.contentMode = .scaleAspectFill
                    imageView.layer.cornerRadius = 16
                    imageView.clipsToBounds = true
                    imageView.kf.setImage(with: photo.imageURL)

                    return imageView
                }()
                previewViewController.view = imageView

                if photo.width > 0 {
                    let width: CGFloat = UIScreen.main.bounds.width - 48
                    let height = width * (photo.height / photo.width)
                    previewViewController.preferredContentSize = CGSize(width: width, height: height)
                }

                return previewViewController
            },
            actionProvider: { [weak self] _ in
                let title = "Remove from Favourites"
                let image = UIImage(systemName: "heart.slash")

                let removeAction = UIAction(title: title, image: image) { [weak self] _ in
                    self?.viewModel.removeFavourite(at: indexPath.item)
                }

                return UIMenu(children: [removeAction])
            }

        )
    }

    func collectionView(
        _ collectionView: UICollectionView,
        willPerformPreviewActionForMenuWith configuration: UIContextMenuConfiguration,
        animator: any UIContextMenuInteractionCommitAnimating
    ) {
        guard let indexPath = configuration.identifier as? IndexPath else { return }
        animator.addCompletion { [weak self] in
            self?.viewModel.didSelectPhoto(at: indexPath.item)
        }
    }
}
