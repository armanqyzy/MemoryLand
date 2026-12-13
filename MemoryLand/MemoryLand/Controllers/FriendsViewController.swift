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
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // memories are edited and saved on other screens, so read them again when coming back
        friends = SampleData.friends
        tableView.reloadData()
    }

    /// opens the places list of the tapped friend (same as the List button on the map).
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

// UITableViewDataSource

extension FriendsViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // All friends plus one "More friends coming" cell at the end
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

// UITableViewDelegate

extension FriendsViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // the last cell is not a friend, so nothing happens on tap
        guard indexPath.row < friends.count else { return }
        openPlaces(of: friends[indexPath.row])
    }
}
