//
//  PhotoGridCollectionView.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import UIKit

class PhotoGridCollectionView: UICollectionView {

    init() {
        super.init(frame: .zero, collectionViewLayout: Self.makeLayout())

        self.backgroundColor = .clear
        self.register(
            PhotoCell.self,
            forCellWithReuseIdentifier: PhotoCell.reuseIdentifier
        )
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private static func makeLayout() -> UICollectionViewLayout {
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
