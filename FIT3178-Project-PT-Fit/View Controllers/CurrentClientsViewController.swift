//
//  CurrentClientsViewController.swift
//  FIT3178-Project-PT-Fit
//
//  Created by Leon Ma on 6/6/2024.
//

import UIKit

class CurrentClientsViewController: UITableViewController, UISearchResultsUpdating {
    
    let SECTION_CLIENT = 0
    let SECTION_INFO = 1
    let CELL_CLIENT = "currentClientCell"
    let CELL_INFO = "currentClientTotalCell"
    var clientList: [Client] = []
    var listingFiltered: [Client] = []

    var databaseController: DatabaseProtocol?

    override func viewDidLoad() {
        super.viewDidLoad()

        let appDelegate = UIApplication.shared.delegate as? AppDelegate
        databaseController = appDelegate?.databaseController

        listingFiltered = clientList

        let searchController = UISearchController(searchResultsController: nil)
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search All Clients"
        navigationItem.searchController = searchController

        definesPresentationContext = true

        fetchClientsFromDatabase()
    }

    func fetchClientsFromDatabase() {
        databaseController?.fetchAllCurrentClients { clients in
            self.clientList = clients
            self.listingFiltered = clients
            self.tableView.reloadData()
        }
    }

    func updateSearchResults(for searchController: UISearchController) {
        guard let searchText = searchController.searchBar.text?.lowercased() else {
            return
        }
        if searchText.count > 0 {
            listingFiltered = clientList.filter({ (client: Client) -> Bool in
                return (client.name?.lowercased().contains(searchText) ?? false)
            })
        } else {
            listingFiltered = clientList
        }
        tableView.reloadData()
    }

    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case SECTION_INFO:
            return 1 // Return the number of rows for the info section
        case SECTION_CLIENT:
            return listingFiltered.count // Return the number of clients in the filtered list
        default:
            return 0
        }
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == SECTION_CLIENT {
            // Configure and return a client cell
            let clientCell = tableView.dequeueReusableCell(withIdentifier: CELL_CLIENT, for: indexPath)

            var content = clientCell.defaultContentConfiguration()
            let client = listingFiltered[indexPath.row]
            content.text = "Name: \(client.name ?? "")"
            content.secondaryText = "Age: \(client.age ?? -1)"
            clientCell.contentConfiguration = content

            return clientCell
        } else {
            // Configure and return an info cell instead
            let infoCell = tableView.dequeueReusableCell(withIdentifier: CELL_INFO, for: indexPath)

            var content = infoCell.defaultContentConfiguration()
            if clientList.isEmpty {
                content.text = "No available client listings, please wait for new clients to become available."
            } else {
                content.text = "\(clientList.count) Clients available for booking"
            }
            infoCell.contentConfiguration = content

            return infoCell
        }
    }
    
    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete && indexPath.section == SECTION_CLIENT {
            let client = listingFiltered[indexPath.row]
            databaseController?.deleteCurrentClient(client: client)
        }
    }
    
    // Override to support conditional editing of the table view.
    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        // Return false if you do not want the specified item to be editable.
        switch indexPath.section {
        case SECTION_INFO:
            return false
        case SECTION_CLIENT:
            return true
        default:
            return false
        }
    }
    
    func updateNavigationItemTitle() {
        databaseController?.getNumberOfClientRequests { [weak self] count, error in
            guard let self = self else { return }
            if let error = error {
                print("Error fetching client requests: \(error.localizedDescription)")
            } else {
                self.setNavigationItemTitle(count: count)
            }
        }
    }
    
    func setNavigationItemTitle(count: Int) {
        let title = "(\(count)) >"
        self.navigationItem.rightBarButtonItem = UIBarButtonItem(title: title, style: .plain, target: self, action: #selector(self.addButtonTapped))
    }

    @objc func addButtonTapped() {
        performSegue(withIdentifier: "showPossibleClientsSegue", sender: self)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateNavigationItemTitle()
        fetchClientsFromDatabase()
    }

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
    }
}
