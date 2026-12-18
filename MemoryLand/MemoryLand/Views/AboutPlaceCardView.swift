//
//  AboutPlaceCardView.swift
//  MemoryLand
//
//  Created by Anara Arman on 18.12.2026.
//

import UIKit

// the "About this place" card on the memory screen.
// it loads the text from Wikipedia itself and shows loading, loaded or error.
// the layout is in MemoryDetail.storyboard
class AboutPlaceCardView: UIView {

    // MARK: - outlets

    @IBOutlet private weak var aboutTextLabel: UILabel!
    @IBOutlet private weak var readOnWikipediaButton: UIButton!

    // MARK: - data

    // the screen opens the article, a view can't present Safari by itself
    var onOpenArticle: ((URL) -> Void)?

    private var service: (any PlaceInfoLoading)?
    private var wikipediaTitle: String?
    private var info: PlaceInfo?

    private var state: ScreenState = .loading {
        didSet { render() }
    }

    // MARK: - lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        layer.cornerRadius = 16
    }

    // MARK: - loading

    // starts loading. a place without a Wikipedia title has no card
    func load(wikipediaTitle title: String?, service: any PlaceInfoLoading) {
        guard let title = title else {
            isHidden = true
            return
        }
        wikipediaTitle = title
        self.service = service
        loadInfo()
    }

    // the service calls back on the main thread, so the labels can be changed right away
    private func loadInfo() {
        guard let title = wikipediaTitle, let service = service else { return }
        state = .loading
        service.loadInfo(for: title) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let info):
                self.info = info
                self.state = .loaded
            case .failure:
                self.info = nil
                self.state = .error
            }
        }
    }

    // MARK: - showing data

    private func render() {
        isHidden = false
        switch state {
        case .loading:
            aboutTextLabel.text = "Loading info from Wikipedia…"
            setReadButton(title: "Read on Wikipedia", isHidden: true)
        case .loaded:
            aboutTextLabel.text = info?.extract
            setReadButton(title: "Read on Wikipedia", isHidden: info?.pageURL == nil)
        case .empty, .error:
            aboutTextLabel.text = "Couldn't load info about this place. Your memory is still saved."
            setReadButton(title: "Try again", isHidden: false)
        }
    }

    // changes the link under the text but keeps its Montserrat font
    private func setReadButton(title: String, isHidden: Bool) {
        readOnWikipediaButton.isHidden = isHidden
        guard var config = readOnWikipediaButton.configuration else { return }
        config.title = title
        readOnWikipediaButton.configuration = config
    }

    // MARK: - actions

    // opens the article. if the info didn't load, the same button tries again
    @IBAction private func readOnWikipediaTapped(_ sender: UIButton) {
        if state == .error {
            loadInfo()
            return
        }
        guard let url = info?.pageURL else { return }
        onOpenArticle?(url)
    }
}
