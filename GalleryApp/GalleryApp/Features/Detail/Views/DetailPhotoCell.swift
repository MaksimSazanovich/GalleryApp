//
//  DetailPhotoCell.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import Kingfisher
import SnapKit
import UIKit

final class DetailPhotoCell: UICollectionViewCell {
    static let reuseIdentifier: String = "DetailPhotoCell"

    private var imageHeightConstraint: Constraint?
    private var currentAspectRatio: CGFloat = 1

    private let scrollView = UIScrollView()
    private let scrollContentView = UIView()

    private lazy var imageView: UIImageView = {
        let image = UIImageView()

        image.contentMode = .scaleAspectFit

        return image
    }()

    private let shimmerView = ShimmerView()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 22, weight: .bold)
        label.textColor = .label
        label.textAlignment = .natural
        label.numberOfLines = 0
        return label
    }()

    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .callout)
        label.textColor = .secondaryLabel
        label.textAlignment = .natural
        label.numberOfLines = 0
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)

        setupUI()
        setupLayout()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        updateImageHeight()
    }

    private func setupUI() {
        contentView.addSubview(scrollView)
        scrollView.addSubview(scrollContentView)
        scrollContentView.addSubview(imageView)
        scrollContentView.addSubview(shimmerView)
        scrollContentView.addSubview(titleLabel)
        scrollContentView.addSubview(descriptionLabel)
    }

    private func setupLayout() {

        scrollView.snp.makeConstraints { make in
            make.edges.equalTo(contentView.safeAreaLayoutGuide)
        }

        scrollContentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
        }

        imageView.snp.makeConstraints { make in
            make.top.horizontalEdges.equalToSuperview()
            imageHeightConstraint = make.height.equalTo(300).constraint
        }

        shimmerView.snp.makeConstraints { make in
            make.edges.equalTo(imageView)
        }

        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(imageView.snp.bottom).offset(16)
            make.horizontalEdges.equalToSuperview().inset(16)
        }

        descriptionLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
            make.horizontalEdges.equalToSuperview().inset(16)
            make.bottom.equalToSuperview().inset(24)
        }
    }

    func configure(with photo: Photo) {
        shimmerView.startAnimating()
        if photo.width > 0 {
            currentAspectRatio = photo.height / photo.width
            updateImageHeight()
        }
        imageView.kf.setImage(with: photo.imageURL) { [weak self] _ in
            self?.shimmerView.stopAnimating()
        }
        titleLabel.text = photo.title
        descriptionLabel.text = photo.description
    }

    override func prepareForReuse() {
        super.prepareForReuse()

        shimmerView.stopAnimating()
        imageView.kf.cancelDownloadTask()
        imageView.image = nil
        scrollView.setContentOffset(.zero, animated: false)
    }

    private func updateImageHeight() {
        guard contentView.bounds.width > 0, contentView.bounds.height > 0 else { return }
        let proportionalHeight = contentView.bounds.width * currentAspectRatio
        let isLandscape = contentView.bounds.width > contentView.bounds.height
        let targetHeight = isLandscape ? min(proportionalHeight, contentView.bounds.height * 0.85) : proportionalHeight
        imageHeightConstraint?.update(offset: targetHeight)
    }
}
