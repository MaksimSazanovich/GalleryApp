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

    private let imageView: UIImageView = {
        let imageView = UIImageView()

        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true

        return imageView
    }()

    private let shimmerView = ShimmerView()

    private let heartView: UIImageView = {
        let imageView = UIImageView()

        imageView.contentMode = .scaleAspectFit
        imageView.image = UIImage(systemName: "heart.fill")
        imageView.tintColor = .white
        imageView.isHidden = true

        return imageView
    }()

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
        contentView.addSubview(heartView)
    }

    private func setupLayout() {
        shimmerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        heartView.snp.makeConstraints { make in
            make.bottom.leading.equalToSuperview().inset(3)
            make.width.height.equalTo(15)
        }
    }

    func configure(model: Photo) {
        shimmerView.startAnimating()
        imageView.kf.setImage(
            with: model.thumbURL,
            options: [.transition(.fade(0.2))]
        ) { [weak self] _ in
            self?.shimmerView.stopAnimating()
        }
        heartView.isHidden = !model.isFavourite
    }

    override func prepareForReuse() {
        super.prepareForReuse()

        shimmerView.stopAnimating()
        imageView.kf.cancelDownloadTask()
        imageView.image = nil
        heartView.isHidden = true
    }

    func showSkeleton() {
        imageView.image = nil
        heartView.isHidden = true
        shimmerView.startAnimating()
    }
}
