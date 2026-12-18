//
//  PhotoPagerView.swift
//  MemoryLand
//
//  Created by Anara Arman on 18.12.2026.
//

import UIKit

// photos side by side in a paging scroll view, like in the Photos app
class PhotoPagerView: UIView, UIScrollViewDelegate {

    var onPageChanged: ((Int) -> Void)?
    // called on a single tap (the detail screen opens the full screen viewer)
    var onTap: (() -> Void)?

    var allowsZoom = false
    // .scaleAspectFill on the detail screen, .scaleAspectFit in the full screen viewer
    var photoContentMode: UIView.ContentMode = .scaleAspectFill

    private(set) var currentIndex = 0
    private var photoNames: [String] = []

    private let pagingScrollView = UIScrollView()
    // one small scroll view per photo, it is what zooms
    private var zoomScrollViews: [UIScrollView] = []
    private var imageViews: [UIImageView] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        setUp()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUp()
    }

    private func setUp() {
        clipsToBounds = true
        pagingScrollView.isPagingEnabled = true
        pagingScrollView.showsHorizontalScrollIndicator = false
        pagingScrollView.delegate = self
        addSubview(pagingScrollView)

        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(doubleTapped(_:)))
        doubleTap.numberOfTapsRequired = 2
        addGestureRecognizer(doubleTap)

        let singleTap = UITapGestureRecognizer(target: self, action: #selector(singleTapped))
        // wait a moment to be sure it is not a double tap
        singleTap.require(toFail: doubleTap)
        addGestureRecognizer(singleTap)
    }

    // MARK: - showing photos

    // shows the photos and opens the one at `index`
    func show(photoNames names: [String], at index: Int) {
        if names != photoNames {
            photoNames = names
            rebuildPages()
        }
        scroll(to: index, animated: false)
    }

    func scroll(to index: Int, animated: Bool) {
        guard index >= 0, index < photoNames.count else { return }
        resetZoom()
        currentIndex = index
        let offset = CGPoint(x: CGFloat(index) * pagingScrollView.bounds.width, y: 0)
        pagingScrollView.setContentOffset(offset, animated: animated)
    }

    // the photos slide in from the side (used when the memory changes)
    func slideIn(from side: CATransitionSubtype) {
        let transition = CATransition()
        transition.type = .push
        transition.subtype = side
        transition.duration = 0.3
        transition.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        layer.add(transition, forKey: "slide")
    }

    private func rebuildPages() {
        zoomScrollViews.forEach { $0.removeFromSuperview() }
        zoomScrollViews = []
        imageViews = []

        for name in photoNames {
            let zoomScrollView = UIScrollView()
            zoomScrollView.delegate = self
            zoomScrollView.minimumZoomScale = 1
            zoomScrollView.maximumZoomScale = allowsZoom ? 4 : 1
            zoomScrollView.showsHorizontalScrollIndicator = false
            zoomScrollView.showsVerticalScrollIndicator = false
            zoomScrollView.contentInsetAdjustmentBehavior = .never

            let imageView = UIImageView(image: PhotoStore.image(named: name))
            imageView.contentMode = photoContentMode
            imageView.clipsToBounds = true

            zoomScrollView.addSubview(imageView)
            pagingScrollView.addSubview(zoomScrollView)
            zoomScrollViews.append(zoomScrollView)
            imageViews.append(imageView)
        }
        setNeedsLayout()
    }

    // pages are placed in a row, each one as wide as the view
    override func layoutSubviews() {
        super.layoutSubviews()
        pagingScrollView.frame = bounds
        let pageSize = bounds.size

        for (index, zoomScrollView) in zoomScrollViews.enumerated() {
            zoomScrollView.frame = CGRect(x: CGFloat(index) * pageSize.width, y: 0,
                                          width: pageSize.width, height: pageSize.height)
            if zoomScrollView.zoomScale == 1 {
                imageViews[index].frame = CGRect(origin: .zero, size: pageSize)
                zoomScrollView.contentSize = pageSize
            }
        }
        pagingScrollView.contentSize = CGSize(width: pageSize.width * CGFloat(zoomScrollViews.count),
                                              height: pageSize.height)
        // after rotation or the first layout, stay on the same photo
        pagingScrollView.contentOffset = CGPoint(x: CGFloat(currentIndex) * pageSize.width, y: 0)
    }

    private func resetZoom() {
        for zoomScrollView in zoomScrollViews where zoomScrollView.zoomScale != 1 {
            zoomScrollView.setZoomScale(1, animated: false)
        }
    }

    // MARK: - UIScrollViewDelegate

    // the paging scroll view stopped: find out which photo is open now
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        guard scrollView == pagingScrollView, pagingScrollView.bounds.width > 0 else { return }
        let index = Int(round(pagingScrollView.contentOffset.x / pagingScrollView.bounds.width))
        guard index != currentIndex else { return }
        resetZoom()
        currentIndex = index
        onPageChanged?(index)
    }

    // the small scroll views zoom their image view
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        guard scrollView != pagingScrollView, let index = zoomScrollViews.firstIndex(of: scrollView) else {
            return nil
        }
        return imageViews[index]
    }

    // MARK: - taps

    @objc private func singleTapped() {
        onTap?()
    }

    // double tap zooms in on that spot, another double tap zooms back out
    @objc private func doubleTapped(_ gesture: UITapGestureRecognizer) {
        guard allowsZoom, currentIndex < zoomScrollViews.count else { return }
        let zoomScrollView = zoomScrollViews[currentIndex]

        if zoomScrollView.zoomScale > 1 {
            zoomScrollView.setZoomScale(1, animated: true)
        } else {
            let point = gesture.location(in: imageViews[currentIndex])
            let size = CGSize(width: zoomScrollView.bounds.width / 2.5, height: zoomScrollView.bounds.height / 2.5)
            let rect = CGRect(x: point.x - size.width / 2, y: point.y - size.height / 2,
                              width: size.width, height: size.height)
            zoomScrollView.zoom(to: rect, animated: true)
        }
    }
}
