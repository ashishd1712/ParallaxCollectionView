//
//  ViewController.swift
//  ParallaxCollectionView
//
//  Created by Ashish Dutt on 05/10/25.
//

import UIKit
import SDWebImage

class ViewController: UIViewController {

    @IBOutlet weak var collectionView: UICollectionView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.collectionViewLayout = createCompositionalLayout()
        collectionView.decelerationRate = .fast
    }

    private func createCompositionalLayout() -> UICollectionViewLayout {
        let layout = UICollectionViewCompositionalLayout { [weak self] (sectionIndex: Int, layoutEnvironment: NSCollectionLayoutEnvironment) -> NSCollectionLayoutSection in
            if sectionIndex == 0 {
                let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .estimated(100))
                let item = NSCollectionLayoutItem(layoutSize: itemSize)
                let group = NSCollectionLayoutGroup.vertical(layoutSize: itemSize, subitems: [item])
                let section = NSCollectionLayoutSection(group: group)
                section.interGroupSpacing = 10
                section.contentInsets = .init(top: 10, leading: 15, bottom: 10, trailing: 15)
                
                return section
            } else {
                let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .estimated(300))
                let item = NSCollectionLayoutItem(layoutSize: itemSize)
                let group = NSCollectionLayoutGroup.horizontal(layoutSize: itemSize, subitems: [item])
                group.contentInsets = .init(top: 0, leading: 40, bottom: 0, trailing: 40)
                let section = NSCollectionLayoutSection(group: group)
                section.interGroupSpacing = 10
                section.contentInsets = .init(top: 20, leading: 40, bottom: 10, trailing: 40)
                section.orthogonalScrollingBehavior = .groupPagingCentered
                
                section.visibleItemsInvalidationHandler = { visibleItems, contentOffset, environment in
                    let bounds = CGRect(origin: contentOffset, size: environment.container.contentSize)
                    
                    for item in visibleItems {
                        let indexPath = item.indexPath
                        guard let cell = self?.collectionView.cellForItem(at: indexPath) as? ParallaxImageCell else { continue }
                        cell.applyParallax(collectionViewBounds: bounds)
                    }
                }
                
                return section
            }
        }
        layout.configuration.interSectionSpacing = 10
        return layout
    }
}

extension ViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 2
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 5
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if indexPath.section == 0 {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "labelCell", for: indexPath)
            return cell
        } else {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ParallaxImageCell", for: indexPath) as! ParallaxImageCell
            cell.imageView.sd_setImage(with: URL(string: "https://picsum.photos/200"), placeholderImage: UIImage(systemName: "circle.fill"))
            return cell
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let bounds = collectionView.bounds
        for cell in self.collectionView.visibleCells {
            guard let cell = cell as? ParallaxImageCell else { continue }
            cell.applyParallax(collectionViewBounds: bounds)
        }
    }
}

class ParallaxImageCell: UICollectionViewCell {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var imageViewXConstraint: NSLayoutConstraint!
    
    var parallaxOffset: CGFloat = 0 {
        didSet {
            imageViewXConstraint.constant = parallaxOffset
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        parallaxOffset = 0
    }
    
    func applyParallax(collectionViewBounds bounds: CGRect) {
        let visibleCenterX = bounds.midX
        
        // Center X of the cell in the same coordinate space
        let cellCenterX = self.center.x
        
        // Distance from the visible center
        let distanceFromCenter = visibleCenterX - cellCenterX
        
        // Limit it to the max visible horizontal range
        let maxDistance = bounds.width / 2 + self.bounds.width / 2
        
        // Normalize distance (-1 to 1 range)
        let normalizedDistance = distanceFromCenter / maxDistance
        
        // Apply parallax offset (tweak multiplier for subtle effect)
        let maxParallaxOffset: CGFloat = 60
        let parallaxOffset = normalizedDistance * maxParallaxOffset
        
        imageViewXConstraint.constant = parallaxOffset
    }
}
