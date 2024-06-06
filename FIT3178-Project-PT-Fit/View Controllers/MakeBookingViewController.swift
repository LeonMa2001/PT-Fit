//
//  MakeBookingViewController.swift
//  FIT3178-Project-PT-Fit
//
//  Created by Leon Ma on 22/5/2024.
//

import UIKit
import Firebase

class MakeBookingViewController: UIViewController {
    
    
    @IBOutlet weak var nameField: UITextField!
    @IBOutlet weak var ageField: UITextField!
    @IBOutlet weak var contactNumberField: UITextField!
    
    //weak var clientDelegate: AddClientDelegate?
    weak var databaseController: DatabaseProtocol?
    
    @IBAction func submitBookingButton(_ sender: Any) {
        guard let name = nameField.text,
            let ageText = ageField.text,
            let age = Int(ageText),
            let contactNumber = contactNumberField.text else {
        return
        }
        
        if name.isEmpty || ageText.isEmpty || contactNumber.isEmpty || Int(ageText) == nil || !isValidContactNumber(contactNumber) {
            var errorMsg = "Please ensure these fields are correct:\n"
            if name.isEmpty {
                errorMsg += "- Must provide a name\n"
            }
            if ageText.isEmpty {
                errorMsg += "- Must provide an age\n"
            }
            if contactNumber.isEmpty {
                errorMsg += "- Must provide a contact number\n"
            }
            if Int(ageText) == nil {
                errorMsg += "- Age input must be a valid Integer\n"
            }
            if !isValidContactNumber(contactNumber) {
                errorMsg += "- Contact number must be a valid phone number starting with 04"
            }
            
            // Display message
            let alertController = UIAlertController(title: "Not all fields valid", message: errorMsg, preferredStyle: .alert)
            alertController.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
            present(alertController, animated: true, completion: nil)
            return
            
        } else {
            let _ = databaseController?.addClient(name: name, age: age, contactNumber: contactNumber)
            navigationController?.popViewController(animated: false)
        }
    }
    
    func isValidContactNumber(_ contactNumber: String) -> Bool {
        let contactNumberRegex = "^04\\d{8}$"
        let predicate = NSPredicate(format: "SELF MATCHES %@", contactNumberRegex)
        return predicate.evaluate(with: contactNumber)
    }
    
    /*
    @IBOutlet weak var nameField: UITextField!
    @IBOutlet weak var ageField: UITextField!
    @IBOutlet weak var costField: UITextField!
    @IBOutlet weak var availabilitySegmentedControl: UISegmentedControl!
    @IBOutlet weak var informationField: UITextView!
    */
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let appDelegate = UIApplication.shared.delegate as? AppDelegate
        databaseController = appDelegate?.databaseController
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
