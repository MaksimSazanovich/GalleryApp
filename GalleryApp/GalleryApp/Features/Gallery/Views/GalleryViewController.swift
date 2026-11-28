//
//  ViewController.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Combine
import SnapKit
import UIKit

final class GalleryViewController: UIViewController {
    private let viewModel: GalleryViewModel
    private var cancellables: Set<AnyCancellable> = []

    private var photos: [Photo] = []
    private var isLoadingSkeleton = false

    private lazy var collectionView: UICollectionView = {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: makeLayout())
        collectionView.backgroundColor = .clear
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(
            PhotoCell.self,
            forCellWithReuseIdentifier: PhotoCell.reuseIdentifier
        )

        return collectionView
    }()

    private let emptyStateLabel: UILabel = {
        let label = UILabel()

        label.text = "Oops! No images found 😕"
        label.font = .preferredFont(forTextStyle: .title2)
        label.textAlignment = .center
        label.isHidden = true

        return label
    }()

    private let refreshControl = UIRefreshControl()

    init(viewModel: GalleryViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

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
            make.edges.equalToSuperview()
        }
    }

    // MARK: States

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

// MARK: UICollectionViewDataSource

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

// MARK: UICollectionViewDelegate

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
}

// MARK: Layout

extension GalleryViewController {
    private func makeLayout() -> UICollectionViewLayout {
        UICollectionViewCompositionalLayout { _, environment in
            let isLandscape = environment.traitCollection.verticalSizeClass == .compact
            let columns = isLandscape ? 5 : 3
            let spacing: CGFloat = 2

            let itemSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0 / CGFloat(columns)),
                heightDimension: .fractionalHeight(1.0)
            )
            let item = NSCollectionLayoutItem(layoutSize: itemSize)

            let groupSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .fractionalWidth(1.0 / CGFloat(columns))
            )
            let group = NSCollectionLayoutGroup.horizontal(
                layoutSize: groupSize,
                repeatingSubitem: item,
                count: columns
            )
            group.interItemSpacing = .fixed(spacing)

            let section = NSCollectionLayoutSection(group: group)
            section.interGroupSpacing = spacing
            section.contentInsetsReference = .safeArea
            return section
        }
    }
}
