//
//  clientHomePageViewController.swift
//  FIT3178-Project-PT-Fit
//
//  Created by Leon Ma on 24/4/2024.
//

import UIKit
import Firebase

class clientHomePageViewController: UIViewController {

    
    @IBAction func signOutButton(_ sender: Any) {
        do {
            try Auth.auth().signOut()
            // Optionally, transition to the login screen or root view controller
            if let homeViewController = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "LoginViewController") as? LoginViewController {
                self.navigationController?.setViewControllers([homeViewController], animated: true)
            }
        } catch let signOutError as NSError {
            print("Error signing out: %@", signOutError)
            displayMessage(title: "Error", message: "Failed to sign out: \(signOutError.localizedDescription)")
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
