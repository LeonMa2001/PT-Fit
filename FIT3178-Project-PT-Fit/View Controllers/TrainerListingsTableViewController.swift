//
//  TrainerListingsTableViewController.swift
//  FIT3178-Project-PT-Fit
//
//  Created by Leon Ma on 8/5/2024.
//

import UIKit

protocol TrainerSelectionDelegate: AnyObject {
    func trainerSelected(_ trainer: Trainer)
}

class TrainerListingsTableViewController: UITableViewController, UISearchResultsUpdating, DatabaseListener {
    
    let SECTION_TRAINER = 0
    let SECTION_INFO = 1
    let CELL_TRAINER = "trainerCell"
    let CELL_INFO = "trainerTotalCell"
    var trainerList: [Trainer] = []
    var listingFiltered: [Trainer] = []
    weak var delegate: TrainerSelectionDelegate?
    
    var listenerType = ListenerType.trainers
    weak var databaseController: DatabaseProtocol?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let appDelegate = UIApplication.shared.delegate as? AppDelegate
        databaseController = appDelegate?.databaseController
        
        listingFiltered = trainerList
        
        let searchController = UISearchController(searchResultsController: nil)
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search All Heroes"
        navigationItem.searchController = searchController
        
        // This view controlle decides how the search controller is presented
        definesPresentationContext = true
        
        // Uncomment the following line to preserve selection between presentations
        // self.clearsSelectionOnViewWillAppear = false

        // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
        // self.navigationItem.rightBarButtonItem = self.editButtonItem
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
    
    func onTeamChange(change: DatabaseChange, teamTrainers: [Trainer]) {
        // Do nothing
    }
    
    // MARK: - Table view data source
    
    override func numberOfSections(in tableView: UITableView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        let sections = 2
        print("numberOfSections: \(sections)")
        return sections
    }
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case SECTION_INFO:
            return 1 // Return the number of rows for the info section
        case SECTION_TRAINER:
            print("Trainer list count: \(trainerList.count)")
            return trainerList.count // Return the number of trainers in the trainer list
        default:
            return 0
        }
    }
    
    
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        print("cellForRowAt - section: \(indexPath.section), row: \(indexPath.row)")
        if indexPath.section == SECTION_TRAINER {
            print("If condition for trainer is met")
            // Configure and return a hero cell
            let trainerCell = tableView.dequeueReusableCell(withIdentifier: CELL_TRAINER, for: indexPath)
            
            var content = trainerCell.defaultContentConfiguration()
            let trainer = trainerList[indexPath.row]
            content.text = "Name: \(String(describing: trainer.name))"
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
    
    // TODO:
    /*
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let selectedTrainer = listingFiltered[indexPath.row]
        delegate?.trainerSelected(selectedTrainer)
        tableView.deselectRow(at: indexPath, animated: true)
    }
    */
    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        databaseController?.addListener(listener: self)
        print("Added listener for trainers")
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        databaseController?.removeListener(listener: self)
        print("Removed listener for trainers")
    }
    
    func onTrainerListChange(change: DatabaseChange, trainers: [Trainer]) {
        trainerList = trainers
        updateSearchResults(for: navigationItem.searchController!)
        print("Trainer list changed. New list count: \(trainers.count)")
    }
    
    func onTeamChange(change: DatabaseChange, team: [TrainerTeam]) {
        //Do nothing
    }
    
}
