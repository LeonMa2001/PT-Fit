//
//  PossibleClientsViewController.swift
//  FIT3178-Project-PT-Fit
//
//  Created by Leon Ma on 6/6/2024.
//

import UIKit

class PossibleClientsViewController: UITableViewController, UISearchResultsUpdating {
    
    let SECTION_CLIENT = 0
    let SECTION_INFO = 1
    let CELL_CLIENT = "possibleClientCell"
    let CELL_INFO = "possibleClientTotalCell"
    var clientList: [Client] = []
    var requestFiltered: [Client] = []

    var databaseController: DatabaseProtocol?

    override func viewDidLoad() {
        super.viewDidLoad()

        let appDelegate = UIApplication.shared.delegate as? AppDelegate
        databaseController = appDelegate?.databaseController

        requestFiltered = clientList

        let searchController = UISearchController(searchResultsController: nil)
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search All Clients"
        navigationItem.searchController = searchController

        definesPresentationContext = true

        fetchClientsFromDatabase()
    }

    func fetchClientsFromDatabase() {
        databaseController?.fetchAllClients { clients in
            self.clientList = clients
            self.requestFiltered = clients
            self.tableView.reloadData()
        }
    }

    func updateSearchResults(for searchController: UISearchController) {
        guard let searchText = searchController.searchBar.text?.lowercased() else {
            return
        }
        if searchText.count > 0 {
            requestFiltered = clientList.filter({ (client: Client) -> Bool in
                return (client.name?.lowercased().contains(searchText) ?? false)
            })
        } else {
            requestFiltered = clientList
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
            return requestFiltered.count // Return the number of clients in the filtered list
        default:
            return 0
        }
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == SECTION_CLIENT {
            // Configure and return a client cell
            let clientCell = tableView.dequeueReusableCell(withIdentifier: CELL_CLIENT, for: indexPath)

            var content = clientCell.defaultContentConfiguration()
            let client = requestFiltered[indexPath.row]
            content.text = "Name: \(client.name ?? "")"
            content.secondaryText = "Age: \(client.age ?? -1)"
            clientCell.contentConfiguration = content

            return clientCell
        } else {
            // Configure and return an info cell instead
            let infoCell = tableView.dequeueReusableCell(withIdentifier: CELL_INFO, for: indexPath)

            var content = infoCell.defaultContentConfiguration()
            if clientList.isEmpty {
                content.text = "No client requests found, please wait for new clients to contact you."
            } else {
                content.text = "\(clientList.count) Clients requests found"
            }
            infoCell.contentConfiguration = content

            return infoCell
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
    
    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete && indexPath.section == SECTION_CLIENT {
            let client = requestFiltered[indexPath.row]
            databaseController?.deleteClient(client: client)
        }
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let client = requestFiltered[indexPath.row]
        showConfirmationAlert(client: client)
        displayMessage(title: "Party Full", message: "Unable to add more members to party"); tableView.deselectRow(at: indexPath, animated: true)
    }
    
    func showConfirmationAlert(client: Client) {
        let confirmationAlert = UIAlertController(title: "Accept Request", message: "Are you sure you want to accept the client request?", preferredStyle: .alert)
        confirmationAlert.addAction(UIAlertAction(title: "Yes", style: .default, handler: { _ in
            // Action for yes
            let _ = self.databaseController?.addCurrentClient(name: client.name!, age: client.age!, contactNumber: client.contactNumber!)
            self.databaseController?.deleteClient(client: client)
            self.navigationController?.popViewController(animated: false)
        }))
        confirmationAlert.addAction(UIAlertAction(title: "No", style: .cancel, handler: nil))
        present(confirmationAlert, animated: true, completion: nil)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchClientsFromDatabase()
    }

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
    }
}
