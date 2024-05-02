//
//  SignupViewController.swift
//  FIT3178-Project-PT-Fit
//
//  Created by Leon Ma on 24/4/2024.
//

import UIKit
import Firebase

extension UIViewController {
    func displayMessage(title: String, message: String) {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        self.present(alertController, animated: true, completion: nil)
    }
}

class SignupViewController: UIViewController {

    
    @IBOutlet weak var emailField: UITextField!
    @IBOutlet weak var passwordField: UITextField!
    @IBOutlet weak var confirmPasswordField: UITextField!
    @IBOutlet weak var userTypeSegmentedControl: UISegmentedControl!
    
    @IBAction func signupButton(_ sender: Any) {
        
        guard let email = emailField.text, let password = passwordField.text, let confirmPassword = confirmPasswordField.text, let userType = Arrangement(rawValue: Int(userTypeSegmentedControl.selectedSegmentIndex)) else {
        return
        }
        
        if email.isEmpty || password.isEmpty || confirmPassword.isEmpty || password != confirmPassword{
            var errorMsg = "Please ensure these fields are correct:\n"
            if email.isEmpty {
                errorMsg += "- Must provide an email\n"
            }
            if password.isEmpty {
                errorMsg += "- Must provide password\n"
            }
            if confirmPassword.isEmpty {
                errorMsg += "- Must provide confirmation password\n"
            }
            if password != confirmPassword {
                errorMsg += "- Must ensure password and confirmation password match\n"
            }
            
            displayMessage(title: "Not all fields valid", message: errorMsg)
            return
        }
        
        register(email: email, password: password)
    }
    
    func register(email: String, password: String){
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            if error != nil {
                self.displayMessage(title: "Failed to register user\n", message: "Ensure valid email is being registered")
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
