//
//  Client.swift
//  FIT3178-Project-PT-Fit
//
//  Created by Leon Ma on 1/5/2024.
//

import UIKit
import FirebaseFirestoreSwift

class Client: NSObject, Codable {
    @DocumentID var id: String?
    var name: String?
    var age: Int?
    var contactNumber: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case age
        case contactNumber
    }
}
