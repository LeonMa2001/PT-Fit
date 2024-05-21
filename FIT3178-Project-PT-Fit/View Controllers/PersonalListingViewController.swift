//
//  PersonalListingViewController.swift
//  FIT3178-Project-PT-Fit
//
//  Created by Leon Ma on 3/5/2024.
//

import UIKit
import Firebase

class PersonalListingViewController: UIViewController {

    
    @IBOutlet weak var nameField: UITextField!
    @IBOutlet weak var ageField: UITextField!
    @IBOutlet weak var costField: UITextField!
    @IBOutlet weak var availabilitySegmentedControl: UISegmentedControl!
    @IBOutlet weak var informationField: UITextView!
    
    weak var trainerDelegate: AddTrainerDelegate?
    weak var databaseController: DatabaseProtocol?
    
    @IBAction func submitListingButton(_ sender: Any) {
        guard let name = nameField.text,
            let ageText = ageField.text,
            let age = Int(ageText),
            let costText = costField.text,
            let cost = Int(costText),
            let information = informationField.text else {
        return
        }
        
        let availability = availabilitySegmentedControl.selectedSegmentIndex
        
        if name.isEmpty || ageText.isEmpty || costText.isEmpty || information.isEmpty || Int(ageText) == nil || Int(costText) == nil {
            var errorMsg = "Please ensure these fields are correct:\n"
            if name.isEmpty {
                errorMsg += "- Must provide a name\n"
            }
            if ageText.isEmpty {
                errorMsg += "- Must provide an age\n"
            }
            if costText.isEmpty {
                errorMsg += "- Must provide a cost (per/hour) \n"
            }
            if information.isEmpty {
                errorMsg += "- Must provide some information about yourself\n"
            }
            if Int(ageText) == nil {
                errorMsg += "- Age input must be a valid Integer"
            }
            if Int(costText) == nil {
                errorMsg += "- Cost input must be a valid Integer"
            }
            
            // Display message
            let alertController = UIAlertController(title: "Not all fields valid", message: errorMsg, preferredStyle: .alert)
            alertController.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
            present(alertController, animated: true, completion: nil)
            return
            
        } else {
            let _ = databaseController?.addTrainer(name: name, age: age, cost: cost, information: information, preferredArrangement: availability)
            navigationController?.popViewController(animated: false)
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        let appDelegate = UIApplication.shared.delegate as? AppDelegate
        databaseController = appDelegate?.databaseController
        // Do any additional setup after loading the view.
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
