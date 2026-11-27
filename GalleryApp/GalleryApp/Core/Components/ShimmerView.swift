//
//  ShimmerView.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import UIKit

final class ShimmerView: UIView {
    private let gradientLayer = CAGradientLayer()
    private let animationKey = "shimmerAnimation"

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupGradient()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
    }

    func startAnimating() {
        isHidden = false
        guard gradientLayer.animation(forKey: animationKey) == nil else { return }

        let animation = CABasicAnimation(keyPath: "locations")
        animation.fromValue = [-1.0, -0.5, 0.0]
        animation.toValue = [1.0, 1.5, 2.0]
        animation.duration = 1.2
        animation.repeatCount = .infinity
        gradientLayer.add(animation, forKey: animationKey)
    }

    func stopAnimating() {
        gradientLayer.removeAnimation(forKey: animationKey)
        isHidden = true
    }

    private func setupGradient() {
        updateColors()
        gradientLayer.startPoint = CGPoint(x: 0.0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1.0, y: 0.5)
        gradientLayer.locations = [0.0, 0.5, 1.0]
        layer.addSublayer(gradientLayer)

        registerForTraitChanges([UITraitUserInterfaceStyle.self]) { (self: Self, _) in
            self.updateColors()
        }
    }

    private func updateColors() {
        let base = UIColor.systemGray5.cgColor
        let highlight = UIColor.systemGray4.cgColor
        gradientLayer.colors = [base, highlight, base]
    }
}
