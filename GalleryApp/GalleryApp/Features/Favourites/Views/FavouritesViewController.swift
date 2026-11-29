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

    // MARK: - Properties

    private let viewModel: FavouritesViewModel
    private var cancellables: Set<AnyCancellable> = []

    // MARK: - UI Elements

    private lazy var collectionView: PhotoGridCollectionView = {
        let collectionView = PhotoGridCollectionView()

        collectionView.dataSource = self
        collectionView.delegate = self

        return collectionView
    }()

    private let emptyStateStack: UIStackView = {

        let imageView: UIImageView = {
            let imageView = UIImageView()

            imageView.contentMode = .scaleAspectFit
            imageView.image = UIImage(systemName: "heart")
            imageView.tintColor = .secondaryLabel

            return imageView
        }()

        imageView.snp.makeConstraints { make in
            make.width.height.equalTo(54)
        }

        let title: UILabel = {
            let label = UILabel()

            label.text = "No Favourites Yet"
            label.font = .systemFont(ofSize: 22, weight: .bold)
            label.textAlignment = .center
            label.numberOfLines = 0

            return label
        }()

        let sublitle: UILabel = {
            let label = UILabel()

            label.text = "Photos you save will appear here."
            label.font = .preferredFont(forTextStyle: .body)
            label.tintColor = .secondaryLabel
            label.textAlignment = .center
            label.numberOfLines = 0

            return label
        }()

        let stack = UIStackView(arrangedSubviews: [
            imageView,
            title,
            sublitle
        ])

        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 12
        stack.isHidden = true

        return stack
    }()

    // MARK: - Inits

    init(viewModel: FavouritesViewModel) {
        self.viewModel = viewModel

        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        setupTitle()
        setupCollectionView()
        setupEmptyStateStack()

        bindViewModel()

        viewModel.loadPhotos()
    }

    // MARK: - Setup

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

    private func setupEmptyStateStack() {
        view.addSubview(emptyStateStack)

        emptyStateStack.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.horizontalEdges.equalToSuperview().inset(24)
        }
    }

    // MARK: - Bindings

    private func bindViewModel() {
        viewModel.$state
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                self?.render(state: state)
            }
            .store(in: &cancellables)
    }

    // MARK: - State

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
        emptyStateStack.isHidden = false
    }

    private func showContent() {
        collectionView.reloadData()
        emptyStateStack.isHidden = true
    }

    private func showFailed(error: Error) {
        collectionView.reloadData()
        emptyStateStack.isHidden = true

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

// MARK: - UICollectionViewDataSource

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

// MARK: - UICollectionViewDelegate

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
