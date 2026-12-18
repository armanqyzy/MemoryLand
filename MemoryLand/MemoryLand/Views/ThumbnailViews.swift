//
//  ThumbnailViews.swift
//  MemoryLand
//
//  Created by Anara Arman on 18.12.2026.
//

import UIKit

// small photo in the "Photos" row of the edit form.
// a stack view uses the intrinsic size, so we don't need size constraints in code
class ThumbnailImageView: UIImageView {
    override var intrinsicContentSize: CGSize {
        CGSize(width: 72, height: 72)
    }
}

// small photo button under the full screen viewer
class ThumbnailButton: UIButton {
    override var intrinsicContentSize: CGSize {
        CGSize(width: 56, height: 56)
    }
}
