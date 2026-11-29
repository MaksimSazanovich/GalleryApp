//
//  DetailViewController.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Combine
import Kingfisher
import SnapKit
import UIKit

final class DetailViewController: UIViewController {

    // MARK: - Properties

    private let viewModel: DetailViewModel
    private var cancellables: Set<AnyCancellable> = []

    private var hasAppeared = false

    // MARK: - UI Elements

    private let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)

        collectionView.isPagingEnabled = true
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.register(DetailPhotoCell.self, forCellWithReuseIdentifier: DetailPhotoCell.reuseIdentifier)

        return collectionView
    }()

    private lazy var favouriteButton = UIBarButtonItem(
        image: UIImage(
            systemName: viewModel.currentPhoto.isFavourite
            ? "heart.fill"
            : "heart"
        ),
        style: .plain,
        target: self,
        action: #selector(onDidTapLike)
    )

    // MARK: - Inits

    init(viewModel: DetailViewModel) {
        self.viewModel = viewModel

        super.init(nibName: nil, bundle: nil)

        hidesBottomBarWhenPushed = true
        navigationItem.largeTitleDisplayMode = .never
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemBackground

        setupNavigationBar()
        setupCollectionView()

        bindViewModel()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        hasAppeared = true
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard !hasAppeared, collectionView.bounds.width > 0 else { return }
        collectionView.collectionViewLayout.invalidateLayout()
        let offsetX = CGFloat(viewModel.index) * collectionView.bounds.width
        collectionView.setContentOffset(CGPoint(x: offsetX, y: 0), animated: false)
    }

    // MARK: - Setup

    private func setupCollectionView() {
        view.addSubview(collectionView)

        collectionView.dataSource = self
        collectionView.delegate = self

        collectionView.snp.makeConstraints { make in
            make.edges.equalTo(view.safeAreaLayoutGuide)
        }
    }

    private func setupNavigationBar() {
        navigationItem.largeTitleDisplayMode = .never
        navigationItem.rightBarButtonItem = favouriteButton
    }

    // MARK: - Bindings

    private func bindViewModel() {
        viewModel.$currentPhoto
            .receive(on: DispatchQueue.main)
            .sink { [weak self] photo in
                self?.updateFavouriteButton(isFavourite: photo.isFavourite)
            }
            .store(in: &cancellables)
    }

    // MARK: - Actions

    @objc private func onDidTapLike() {
        viewModel.didTapFavourite()
    }

    private func updateFavouriteButton(isFavourite: Bool) {
        favouriteButton.image = UIImage(systemName: isFavourite ? "heart.fill" : "heart")
    }
}

// MARK: - UICollectionViewDataSource

extension DetailViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel.photos.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: DetailPhotoCell.reuseIdentifier, for: indexPath
        ) as? DetailPhotoCell else {
            return UICollectionViewCell()
        }

        cell.configure(with: viewModel.photos[indexPath.item])

        return cell
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension DetailViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        collectionView.bounds.size
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        guard scrollView.bounds.width > 0 else { return }
        let page = Int(round(scrollView.contentOffset.x / scrollView.bounds.width))
        viewModel.didMove(to: page)
    }

    override func viewWillTransition(
        to size: CGSize,
        with coordinator: any UIViewControllerTransitionCoordinator
    ) {
        super.viewWillTransition(to: size, with: coordinator)
        let currentIndex = viewModel.index
        coordinator.animate(alongsideTransition: { _ in
            self.collectionView.collectionViewLayout.invalidateLayout()
            self.collectionView.layoutIfNeeded()
            let indexPath = IndexPath(item: currentIndex, section: 0)
            self.collectionView.scrollToItem(
                at: indexPath,
                at: .centeredHorizontally,
                animated: false
            )
        })
    }
}
