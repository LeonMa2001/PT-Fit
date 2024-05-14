//
//  SelectedTrainerViewController.swift
//  FIT3178-Project-PT-Fit
//
//  Created by Leon Ma on 14/5/2024.
//

import UIKit

class SelectedTrainerViewController: UIViewController, TrainerSelectionDelegate {

    @IBOutlet weak var trainerName: UILabel!
    @IBOutlet weak var trainerAge: UILabel!
    @IBOutlet weak var trainerCost: UILabel!
    @IBOutlet weak var trainerAvailability: UILabel!
    @IBOutlet weak var trainerInformation: UILabel!
    @IBAction func contactSegueButton(_ sender: Any) {
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
    }
    
    func trainerSelected(_ trainer: Trainer) {
        guard let name = trainer.name,
              let age = trainer.age,
              let cost = trainer.cost,
              let preferredArrangement = trainer.preferredArrangement,
              let information = trainer.information else {
            
            trainerName.text = "No Name Provided"
            trainerAge.text = "No Age Provided"
            trainerCost.text = "No Cost Provided"
            trainerInformation.text = "No Information Provided"
            return
        }

        trainerName.text = name
        trainerAge.text = "\(age)"
        trainerCost.text = "\(cost)"
        trainerAvailability.text = "\(String(describing: Arrangement(rawValue: preferredArrangement)))"
        trainerInformation.text = information
    }
    
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
