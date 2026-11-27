//
//  PhotoCell.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Kingfisher
import SnapKit
import UIKit

final class PhotoCell: UICollectionViewCell {
    static let reuseIdentifier: String = "PhotoCell"

    private var model: Photo?

    private let imageView: UIImageView = {
        let imageView = UIImageView()

        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true

        return imageView
    }()

    private let shimmerView = ShimmerView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .secondarySystemBackground

        setupUI()
        setupLayout()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        contentView.clipsToBounds = true

        contentView.addSubview(shimmerView)
        contentView.addSubview(imageView)
    }

    private func setupLayout() {
        shimmerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    func configure(model: Photo) {
        self.model = model

        shimmerView.startAnimating()
        imageView.kf.setImage(
            with: model.thumbURL,
            options: [.transition(.fade(0.2))]
        ) { [weak self] _ in
            self?.shimmerView.stopAnimating()
        }
    }

    override func prepareForReuse() {
        super.prepareForReuse()

        shimmerView.stopAnimating()
        imageView.kf.cancelDownloadTask()
        imageView.image = nil
    }

    func showSkeleton() {
        imageView.image = nil
        shimmerView.startAnimating()
    }
}
