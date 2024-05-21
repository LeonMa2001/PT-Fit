//
//  TrainerListingsTableViewController.swift
//  FIT3178-Project-PT-Fit
//
//  Created by Leon Ma on 8/5/2024.
//
// STOP UNDOING E VERYEYTIVAASODOAS
// ASJBDIABSIDAISBFAS
import UIKit

class TrainerListingsTableViewController: UITableViewController, UISearchResultsUpdating {

    let SECTION_TRAINER = 0
    let SECTION_INFO = 1
    let CELL_TRAINER = "trainerCell"
    let CELL_INFO = "trainerTotalCell"
    var trainerList: [Trainer] = []
    var listingFiltered: [Trainer] = []

    var databaseController: DatabaseProtocol?

    override func viewDidLoad() {
        super.viewDidLoad()

        let appDelegate = UIApplication.shared.delegate as? AppDelegate
        databaseController = appDelegate?.databaseController

        listingFiltered = trainerList

        let searchController = UISearchController(searchResultsController: nil)
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search All Trainers"
        navigationItem.searchController = searchController

        definesPresentationContext = true

        fetchTrainersFromDatabase()
    }

    func fetchTrainersFromDatabase() {
        databaseController?.fetchAllTrainers { trainers in
            self.trainerList = trainers
            self.listingFiltered = trainers
            self.tableView.reloadData()
            print("Fetched \(trainers.count) trainers from the database.")
        }
    }

    func updateSearchResults(for searchController: UISearchController) {
        guard let searchText = searchController.searchBar.text?.lowercased() else {
            return
        }
        if searchText.count > 0 {
            listingFiltered = trainerList.filter({ (trainer: Trainer) -> Bool in
                return (trainer.name?.lowercased().contains(searchText) ?? false)
            })
        } else {
            listingFiltered = trainerList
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
        case SECTION_TRAINER:
            print("Trainer list count: \(trainerList.count)")
            return listingFiltered.count // Return the number of trainers in the filtered list
        default:
            return 0
        }
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        print("cellForRowAt - section: \(indexPath.section), row: \(indexPath.row)")
        if indexPath.section == SECTION_TRAINER {
            print("If condition for trainer is met")
            // Configure and return a trainer cell
            let trainerCell = tableView.dequeueReusableCell(withIdentifier: CELL_TRAINER, for: indexPath)

            var content = trainerCell.defaultContentConfiguration()
            let trainer = listingFiltered[indexPath.row]
            content.text = "Name: \(trainer.name ?? "")"
            content.secondaryText = "Rating: \(trainer.rating ?? 5)/5"
            trainerCell.contentConfiguration = content

            print("Configuring trainer cell at row \(indexPath.row): \(trainer)")

            return trainerCell
        } else {
            // Configure and return an info cell instead
            let infoCell = tableView.dequeueReusableCell(withIdentifier: CELL_INFO, for: indexPath)

            var content = infoCell.defaultContentConfiguration()
            if trainerList.isEmpty {
                content.text = "No available trainer listings, please wait for new trainers to become available."
            } else {
                content.text = "\(trainerList.count) Trainers available for booking"
            }
            infoCell.contentConfiguration = content

            print("Configuring info cell")
            return infoCell
        }
    }

    // Override to support conditional editing of the table view.
    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        // Return false if you do not want the specified item to be editable.
        switch indexPath.section {
        case SECTION_INFO:
            return false
        case SECTION_TRAINER:
            return false
        default:
            return false
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchTrainersFromDatabase()
        print("Fetching trainers from database")
    }

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showTrainerDetails", // Make sure this matches your segue identifier
            let destinationVC = segue.destination as? SelectedTrainerViewController,
            let selectedIndexPath = tableView.indexPathForSelectedRow {
            let selectedTrainer = listingFiltered[selectedIndexPath.row]
            destinationVC.trainer = selectedTrainer
        }
    }
}
