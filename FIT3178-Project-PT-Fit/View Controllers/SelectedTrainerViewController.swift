//
//  SelectedTrainerViewController.swift
//  FIT3178-Project-PT-Fit
//
//  Created by Leon Ma on 14/5/2024.
//

import UIKit

class SelectedTrainerViewController: UIViewController {

    @IBOutlet weak var trainerName: UILabel!
    @IBOutlet weak var trainerAge: UILabel!
    @IBOutlet weak var trainerCost: UILabel!
    @IBOutlet weak var trainerAvailability: UILabel!
    @IBOutlet weak var trainerInformation: UILabel!
    @IBAction func contactSegueButton(_ sender: Any) {
    }
    @IBAction func makeBookingButton(_ sender: Any) {
    }
    
    var trainer: Trainer?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Update the UI with the trainer details
        updateTrainerDetails()
    }
    
    func updateTrainerDetails() {
        guard let trainer = trainer else {
            trainerName.text = "No Name Provided"
            trainerAge.text = "No Age Provided"
            trainerCost.text = "No Cost Provided"
            trainerAvailability.text = "No Availability Provided"
            trainerInformation.text = "No Information Provided"
            return
        }

        trainerName.text = "Name: \(trainer.name ?? "No Name Provided")"
        trainerAge.text = "Age: \(trainer.age ?? 0)"
        trainerCost.text = "Cost: \(trainer.cost ?? 0)"
        trainerAvailability.text = "Arrangement: \(String(describing: trainer.preferredArrangement))"
        trainerInformation.text = trainer.information ?? "No Information Provided"
    }
}

