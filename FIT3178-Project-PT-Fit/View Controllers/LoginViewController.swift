//
//  LoginViewController.swift
//  FIT3178-Project-PT-Fit
//
//  Created by Leon Ma on 24/4/2024.
//

import UIKit
import Firebase

class LoginViewController: UIViewController {

    
    @IBOutlet weak var emailField: UITextField!
    @IBOutlet weak var passwordField: UITextField!
    @IBOutlet weak var userTypeSegmentedControl: UISegmentedControl!
    
    @IBAction func loginButton(_ sender: Any) {
        guard let email = emailField.text, let password = passwordField.text, let userType = Arrangement(rawValue: Int(userTypeSegmentedControl.selectedSegmentIndex)) else {
        return
        }
        //TODO: Need to check if arrangement is correct (check database
        if email.isEmpty || password.isEmpty{
            var errorMsg = "Please ensure all fields are filled:\n"
            if email.isEmpty {
                errorMsg += "- Must provide an email\n"
            }
            if password.isEmpty {
                errorMsg += "- Must provide password\n"
            }
            
            displayMessage(title: "Not all fields filled", message: errorMsg)
            return
        }
        
        login(email: email, password: password)
        
    }
    
    func login(email: String, password: String) {
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            if error != nil {
                self.displayMessage(title: "Failed to login user\n", message: "Ensure account is registered")
            } else {
                self.performAppropriateSegue()
            }
        }
    }
    
    func performAppropriateSegue(){
        if userTypeSegmentedControl.selectedSegmentIndex == 0 {
            if let homeViewController = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "ClientHomeViewController") as? clientHomePageViewController {
                self.navigationController?.setViewControllers([homeViewController], animated: true)
            }
        } else {
            if let homeViewController = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "TrainerHomeViewController") as? trainerHomePageViewController {
                self.navigationController?.setViewControllers([homeViewController], animated: true)
            }
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        if Auth.auth().currentUser != nil {
            self.performAppropriateSegue()
        }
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
