//
//  Trainer.swift
//  FIT3178-Project-PT-Fit
//
//  Created by Leon Ma on 30/4/2024.
//

import UIKit
import FirebaseFirestoreSwift

enum Arrangement: Int {
    case incall = 0
    case outcall = 1
    case flexible = 2
}

class Trainer: NSObject, Codable {
    @DocumentID var id: String?
    var name: String?
    var age: Int?
    var cost: Int?
    var information: String?
    var preferredArrangement: Int?
    var activeListing: Bool?
    var rating: Int?
}

extension Trainer {
    var trainerarrangement: Arrangement {
        get {
            return Arrangement(rawValue: self.preferredArrangement!)!
        }
        
        set {
            self.preferredArrangement = newValue.rawValue
        }
    }
}

enum CodingKeys: String, CodingKey {
    case id
    case name
    case age
    case cost
    case information
    case preferredArrangement
    case activeListing
    case rating
}

