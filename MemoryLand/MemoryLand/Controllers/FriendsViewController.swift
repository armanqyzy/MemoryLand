//
//  FriendsViewController.swift
//  MemoryLand
//
//  Created by Anara Arman on 06.12.2026.
//

import UIKit

class FriendsViewController: UIViewController {

    @IBOutlet private weak var tableView: UITableView!

    private var friends = SampleData.friends

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Friends"
        tableView.dataSource = self
        tableView.delegate = self
        addHeader()
    }

    private func addHeader() {
        let header = UIView(frame: CGRect(x: 0, y: 0, width: tableView.bounds.width, height: 76))
        let heading = UILabel(frame: CGRect(x: 16, y: 12, width: 300, height: 34))
        heading.text = "Friends"
        heading.font = Theme.title(26)
        heading.textColor = .white
        let subheading = UILabel(frame: CGRect(x: 16, y: 48, width: 300, height: 20))
        subheading.text = "Two travellers, one map"
        subheading.font = Theme.text(13)
        subheading.textColor = .white
        header.addSubview(heading)
        header.addSubview(subheading)
        tableView.tableHeaderView = header
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        // memories are edited and saved on other screens, so read them again when coming back
        friends = SampleData.friends
        tableView.reloadData()
    }

    // opens the places list of the tapped friend (same as the List button on the map)
    private func openPlaces(of friend: Friend) {
        let storyboard = UIStoryboard(name: "Places", bundle: nil)
        guard let placesVC = storyboard.instantiateViewController(
            withIdentifier: "PlacesListViewController"
        ) as? PlacesListViewController else {
            return
        }
        placesVC.friend = friend
        navigationController?.pushViewController(placesVC, animated: true)
    }
}

// MARK: - UITableViewDataSource

extension FriendsViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // all friends plus one "More friends coming" cell at the end
        return friends.count + 1
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.row < friends.count {
            guard let cell = tableView.dequeueReusableCell(withIdentifier: FriendCell.reuseIdentifier,
                for: indexPath) as? FriendCell else {
                    return UITableViewCell()
                }
            cell.configure(with: friends[indexPath.row])
            return cell
        } else {
            return tableView.dequeueReusableCell(withIdentifier: "MoreFriendsCell", for: indexPath)
        }
    }
}

// MARK: - UITableViewDelegate

extension FriendsViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // the last cell is not a friend, so nothing happens on tap
        guard indexPath.row < friends.count else { return }
        openPlaces(of: friends[indexPath.row])
    }
}
