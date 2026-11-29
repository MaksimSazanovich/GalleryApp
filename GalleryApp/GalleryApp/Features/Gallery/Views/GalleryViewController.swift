//
//  ViewController.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Combine
import Kingfisher
import SnapKit
import UIKit

final class GalleryViewController: UIViewController {

    // MARK: - Properties

    private let viewModel: GalleryViewModel
    private var cancellables: Set<AnyCancellable> = []

    private var photos: [Photo] = []
    private var isLoadingSkeleton = false

    // MARK: - UI Elements

    private lazy var collectionView: PhotoGridCollectionView = {
        let collectionView = PhotoGridCollectionView()

        collectionView.dataSource = self
        collectionView.delegate = self

        return collectionView
    }()

    private let emptyStateLabel: UILabel = {
        let label = UILabel()

        label.text = "Oops! No images found 😕"
        label.font = .preferredFont(forTextStyle: .title2)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.isHidden = true

        return label
    }()

    private let refreshControl = UIRefreshControl()

    // MARK: - Inits

    init(viewModel: GalleryViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemBackground

        setupTitle()
        setupCollectionView()
        setupEmptyStateLabel()

        bindViewModel()

        Task {
            await viewModel.loadPhotos()
        }
    }

    // MARK: - Setup

    private func setupTitle() {
        navigationController?.navigationBar.prefersLargeTitles = true
        title = "Gallery"
    }

    private func setupCollectionView() {
        view.addSubview(collectionView)

        collectionView.refreshControl = refreshControl
        refreshControl.addAction(UIAction { [weak self] _ in
            Task {
                await self?.viewModel.refreshPhotos()
            }
        }, for: .valueChanged)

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

    private func render(state: GalleryState) {
        switch state {
        case .idle:
            break
        case .empty:
            showEmpty()
        case .loading:
            showLoading()
        case let .loaded(photos):
            showContent(content: photos)
        case .loadingMore:
            showLoadingMore()
        case let .failed(error):
            showFailed(error: error)
        }
    }

    private func showEmpty() {
        isLoadingSkeleton = false
        collectionView.reloadData()
        emptyStateLabel.isHidden = false
        refreshControl.endRefreshing()
    }

    private func showLoading() {
        isLoadingSkeleton = true
        collectionView.reloadData()
        emptyStateLabel.isHidden = true
    }

    private func showContent(content: [Photo]) {
        isLoadingSkeleton = false
        photos = content
        collectionView.reloadData()
        emptyStateLabel.isHidden = true
        refreshControl.endRefreshing()
    }

    private func showLoadingMore() {
        isLoadingSkeleton = false
        emptyStateLabel.isHidden = true
    }

    private func showFailed(error: Error) {
        isLoadingSkeleton = false
        collectionView.reloadData()
        emptyStateLabel.isHidden = true
        refreshControl.endRefreshing()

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

extension GalleryViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        isLoadingSkeleton ? 18 : photos.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: PhotoCell.reuseIdentifier,
            for: indexPath
        ) as? PhotoCell else {
            return UICollectionViewCell()
        }

        if isLoadingSkeleton {
            cell.showSkeleton()
        } else {
            cell.configure(model: photos[indexPath.item])
        }

        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension GalleryViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        guard !isLoadingSkeleton, indexPath.item >= photos.count - 5 else { return }
        Task {
            await viewModel.loadPhotos()
        }
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard !isLoadingSkeleton else { return }
        viewModel.didSelectPhoto(at: indexPath.item)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        contextMenuConfigurationForItemsAt indexPaths: [IndexPath],
        point: CGPoint
    ) -> UIContextMenuConfiguration? {
        guard !isLoadingSkeleton,
                let indexPath = indexPaths.first,
              indexPath.item < photos.count else {
            return nil
        }

        let photo = photos[indexPath.item]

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
                let title = photo.isFavourite ? "Remove from Favourites" : "Add to Favourites"
                let image = UIImage(systemName: photo.isFavourite ? "heart.slash" : "heart")

                let toggleAction = UIAction(title: title, image: image) { [weak self] _ in
                    self?.viewModel.toggleFavourite(at: indexPath.item)
                }

                return UIMenu(children: [toggleAction])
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
